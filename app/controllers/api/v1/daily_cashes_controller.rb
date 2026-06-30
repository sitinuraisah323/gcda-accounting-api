module Api
  module V1
    class DailyCashesController < ApplicationController
      before_action :set_today_daily_cash, only: [:show_today]
      before_action :count_cash_items, only: [:open_cashier, :close_cashier]
      before_action :check_transaction_status, only: :close_cashier

      # GET /daily_cash
      def index
        @daily_cashes = DailyCash.where(office_id: current_user.office_id).ransack(params[:q]).result
                                 .page(params[:page] || 1).per(params[:per_page] || 10)
                                 .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @daily_cashes = if params[:search]
                          @daily_cashes.search(params[:search])
                        else
                          @daily_cashes
                        end
        serial_daily_cashes = @daily_cashes.map { |daily_cashes| DailyCashSerializer.new(daily_cashes, root: false) }
        response_index(@daily_cashes, serial_daily_cashes, work_cap_status)
      rescue StandardError
        response_bad('Ada kesalahan pada Sistem, silahkan hubungi admin')
      end

      def autocomplete
        @daily_cash = DailyCash.where('office_name ILIKE ?', "%#{params[:query]}%")
                               .order(item: :asc)
                               .limit(10)
        response_success(@daily_cash, 'Data Ditemukan')
      end

      def opening_balance
        response_ok(check_opening_balance)
      end

      def petty_cash_balance
        response_success(check_petty_cash_balance, 'data pettycash')
      end

      # GET /daily_cash/1
      def show_today
        @daily_cash = DailyCashSerializer.new(@daily_cash, root: false)
        response_success(@daily_cash, 'Data Ditemukan')
      end

      # POST /daily_cash
      def create
        @daily_cash = DailyCash.new(daily_cash_params.merge(created_by_id: current_user.id))
        @daily_cash_serial = DailyCashSerializer.new(@daily_cash)

        if @daily_cash.save
          response_created(@daily_cash_serial, 'Data Kasir Tersimpan')
        else
          response_error(@daily_cash, 'Data Kasir Gagal Tersimpan')
        end
      end

      def open_cashier
        past_cashier = DailyCash.where(office_id: current_user.office_id)
        return response_bad('Ada Kasir yang belum tertutup') unless past_cashier.where(status: true).empty?
        return response_bad('Penutupan Kasir Sebelumnya Belum disetujui') if
          past_cashier.where(status: false).last.try(:closing_report).try(:is_approve) == false
        return response_bad('Saldo tidak balance') unless check_opening_balance == @cash_total
        return response_bad('Kasir sudah di buka' ) if  past_cashier.where(date_open: Date.today).present?

        cashier = DailyCash.new(open_cashier_params)
        if cashier.save
          send_notification(notification_hash('Pembukaan'))
          response_created(cashier, 'Data Kasir Terbuka')
        else
          response_error(cashier, 'Data Kasir Gagal Terbuka')
        end
      end

      def close_cashier
        cashier = DailyCash.find_by(status: true, office_id: current_user.office_id)
        return response_bad('Kasir masih tertutup/sudah tertutup') if cashier.nil?
        return response_bad('Kasir tidak bisa ditutup sebelumnya belum disetujui') if cashier.cashier_status == false

        if cashier.update(status: false,
                          closing_report_attributes: closing_params)
          cashier.petty_cash.update(close_petty_cash_params) if cashier.petty_cash.present?
          Cashier::BalanceReconciliationService.new(cashier).call
          send_notification(notification_hash('Penutupan'))
          response_success(cashier, 'Kasir tertutup')
        else
          response_error(cashier, 'Kasir tertutup')
        end
      end

      def post_transaction
        Cashier::StoreReportService.new(data: transaction_rental_cost).execute if params['type'] == 'debit'

        transaction = Cashier::StoreReportService.new(data: transaction_data).execute
        case transaction
        when 'close'
          response_not_found('Kasir Tutup')
        when 'minus'
          response_bad('Tidak cukup saldo')
        else
          response_ok('Data terinput')
        end
      end

      def cashier_status
        cashier = DailyCash.find_by(date_open: Date.today, status: true, office_id: current_user.office_id)

        if cashier.nil?
          response_bad('Kasir masih tutup')
        else
          response_ok('Kasir Sudah Buka')
        end
      end

      def cashier_history_status
        cashier = DailyCash.find_by(status: true, office_id: current_user.office_id)

        if cashier.nil?
          response_bad('Kasir masih tutup')
        else
          response_success(cashier.remaining_balance, 'Kasir Sudah Buka')
        end
      end

      private

      def work_cap_status
        work_cap = WorkingCapital.find_by(requested_office_id: current_user.office_id, status: [:draft, :in_progress, :waiting_approval])
        return {} if work_cap.nil?

        work_cap = WorkingCapitalSerializer.new(work_cap, root: false)
        {
          working_capital: work_cap
        }
      end

      def check_transaction_status
        RestClient.get "#{ENV['API_URL_TRANSACTION']}/api/v1/transaction_approvals/status/#{current_user.office_id}"
      rescue RestClient::BadRequest
        response_bad('Selesaikan semua transaksi terlebih dahulu')
      end

      def check_opening_balance
        DailyCash.where(status: false, office_id: current_user.office_id).last
                 .closing_report.closing_balance
      rescue StandardError
        daily_cash_params[:opening_balance].to_i
      end

      def check_petty_cash_balance
        pettycash = PettyCash.where(office_id: current_user.office_id).last
        {
          opening_petty_cash: pettycash.try(:opening_balance).to_i,
          remaining_petty_cash: pettycash.try(:remaining_balance).to_i,
        }
      end

      def transaction_data
        {
          office_id: current_user.office_id,
          office_name: current_user.office_name,
          type: params[:type],
          balance: params[:balance],
          sge: params[:sge],
          description: params[:description],
          account_id: 1_140_101
        }
      end

      def transaction_rental_cost
        {
          office_id: current_user.office_id,
          office_name: current_user.office_name,
          type: params[:type],
          balance: params[:rental_cost],
          sge: params[:sge],
          description: "Biaya Sewa Pelunasan #{params[:sge]}",
          account_id: 4_110_101
        }
      end

      # Use callbacks to share common setup or constraints between actions.
      def set_today_daily_cash
        @daily_cash = DailyCash.find_by(date_open: Date.today, office_id: current_user.office_id)

        response_not_found('Data Tidak Ditemukan') if @daily_cash.nil?
      end

      def open_cashier_params
        {
          created_by_id: current_user.id,
          office_id: current_user.office_id,
          office_name: current_user.office_name,
          office_code: current_user.office_code,
          cashier_id: current_user.id,
          cashier_name: "#{current_user.first_name} #{current_user.last_name}",
          opening_time: DateTime.now,
          opening_balance: check_opening_balance,
          date_open: Date.today,
          remaining_balance: check_opening_balance,
          cash_report_items_attributes: daily_cash_params[:cash_report_items_attributes] || [],
          status: true,
          petty_cash_attributes: open_petty_cash_params
        }
      end

      def open_petty_cash_params
        {
          created_by_id: current_user.id,
          office_id: current_user.office_id,
          office_name: current_user.office_name,
          cashier_id: current_user.id,
          cashier_name: "#{current_user.first_name} #{current_user.last_name}",
          opening_time: DateTime.now,
          opening_balance: daily_cash_params[:opening_petty_cash],
          date_open: Date.today,
          remaining_balance: daily_cash_params[:opening_petty_cash],
          petty_cash_reports_attributes: daily_cash_params[:petty_cash_reports_attributes] || []
        }
      end

      def notification_hash(status)
        {
          offices: [
            {
              office_id: current_user.office_id.to_s,
              role: 'KU'
            }
          ],
          type: 'siscab',
          subject: "Persetujuan #{status} Kasir",
          body: "#{status} Kasir pelu disetujui",
          url: "#{ENV['SISCAB_URL']}/app/cashflow/all"
        }
      end

      def closing_params
        {
          closing_time: DateTime.now,
          cashier_id: current_user.id,
          closing_balance: params[:closing_balance],
          cash_report_items_attributes: daily_cash_params[:cash_report_items_attributes]
        }
      end

      def close_petty_cash_params
        {
          closing_balance: daily_cash_params[:closing_petty_cash],
          petty_cash_reports_attributes: daily_cash_params[:petty_cash_reports_attributes] || []
        }
      end

      def count_cash_items
        @cash_total = 0
        daily_cash_params[:cash_report_items_attributes].each do |item|
          @cash_total += item[:quantity] * item[:nominal]
        end
      end

      # Only allow a trusted parameter "white list" through.
      def daily_cash_params
        params.permit(:status, :opening_balance, :closing_balance,
                      :opening_petty_cash, :closing_petty_cash,
                      cash_report_items_attributes: [
                        :nominal, :quantity, :money_type
                      ],
                      petty_cash_reports_attributes: [
                      :nominal, :quantity, :money_type, :type
                      ])
      end
    end
  end
end
