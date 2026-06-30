# ledger Controller
module Api
  module V1
    # ledger  Controller
    class CashiersController < ApplicationController
      before_action :date_params
      skip_before_action :current_user, only: :status
      before_action :set_today_cashier, only: [:approve_open_cashier, :approve_close_cashier]
      before_action :is_ku, only: [:approve_close_cashier, :approve_open_cashier]

      # GET /ledger
      def index_ledger_item
        @ledgers = LedgerItem.where(office_id: current_user.office_id)
                             .page(params[:page] || 1).per(params[:per_page] || 10)
                             .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @ledgers = @ledgers.where(created_at: @date_after..@date_before)
        @ledgers = if params[:search]
                     @ledgers.where('ref ILIKE ?', "%#{params[:search]}%")
                   else
                     @ledgers
                   end
        serial_ledgers = @ledgers.map { |ledgers| LedgerItemSerializer.new(ledgers, root: false) }
        response_index(@ledgers, serial_ledgers)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      def approve_open_cashier
        @cashier = DailyCash.where(office_id: current_user.office_id, status: true, cashier_status: false).last if @cashier.nil?

        if @cashier.nil?
          response_bad('Kasir Tutup')
        elsif @cashier.cashier_status == true
          response_bad('Kasir sudah pernah disetujui')
        else
          @cashier.update_attributes(cashier_status: true)
          send_notification(notify_hash('Pembukaan'))
          response_ok('Kasir Berhasil Disetujui')
        end
      end

      def approve_close_cashier
        @cashier = DailyCash.where(office_id: current_user.office_id, status: false).last if @cashier.nil?

        if @cashier.status == true
          response_bad('Kasir Masih Buka')
        elsif @cashier.status == false && @cashier.closing_report.is_approve == true
          response_bad('Penutupan Kasir sudah pernah disetujui')
        else
          @cashier.closing_report.update_attributes(is_approve: true)
          send_notification(notify_hash('Penutupan'))
          response_ok('Penutupan Kasir Berhasil Disetujui')
        end
      end

      def force_open
        return response_bad('Anda Bukan Admin Sispus') unless current_user.office_type == 'head'

        return response_bad('Parameter Tidak Lengkap') unless params.key?(:office_id)

        cashier = Cashier::ForceCashierService.new(params[:office_id])
        response_ok(cashier.open_cashier)
      rescue StandardError => e
        response_bad(e)
      end

      def status
        cashier = DailyCash.where(status: true, office_id: params[:office_id])
        balance = DailyCash.where(office_id: params[:office_id]).last.try(:remaining_balance)
        petty_cash = PettyCash.where(office_id: params[:office_id]).last.try(:remaining_balance)

        if cashier.not_today.present?
          render json: { message: 'Kasir Yang Lalu belum Tertutup',
                         balance: balance, petty_cash: petty_cash }, status: 412
        elsif !cashier.present?
          render json: { message: 'Kasir Masih tutup',
                         balance: balance, petty_cash: petty_cash }, status: 404
        elsif !cashier.approved.present?
          render json: { message: ' Kasir Belum Disetujui',
                         balance: balance, petty_cash: petty_cash }, status: 401
        elsif check_remaining_balance(cashier.last.remaining_balance).negative?
          render json: { message: 'Saldo Kasir Tidak Cukup',
                         balance: balance, petty_cash: petty_cash }, status: 400
        else
          render json: { message: 'kasir terbuka',
                         balance: balance, petty_cash: petty_cash }, status: 200
        end
      end

      def post_transaction
        case params[:type_of_transaction]
        when 'disbursement'
          post_disbursement_transaction
        when 'cancel-disbursement'
          cancel_disbursement_transaction
        when 'prolongation'
          post_prolongation_transaction
        when 'cancel-prolongation'
          cancel_prolongation_transaction
        when 'installment'
          post_installment_transaction
        when 'installment-payment'
          post_installment_payment_transaction
        when 'repayment'
          post_repayment_transaction
        when 'accelerated-installment'
          post_accelerated_installment_transaction
        when 'electronic'
          post_electronic_transaction
        end
      end

      private

      def is_ku
        response_bad('Approval harus Kepala Unit') unless current_user.user_role['role_name'] == 'KU'
      end

      def set_today_cashier
        @cashier = DailyCash.find_by(date_open: Date.today, office_id: current_user.office_id, status: true)
      end

      def post_prolongation_transaction
        transaction = Journals::JournalProlongationService.new(data: params).execute
        response_ok('Data terinput')
      end

      def cancel_prolongation_transaction
        transaction = Journals::CancelJournalProlongationService.new(data: params).execute
        response_ok('Data terinput')
      end

      def post_disbursement_transaction
        transaction = Journals::JournalDisbursementService.new(data: disbursement_payload).execute
        response_ok('Data terinput')
      end

      def cancel_disbursement_transaction
        transaction = Journals::CancelJournalDisbursementService.new(data: disbursement_payload).execute
        response_ok('Data terinput')
      end

      def post_installment_transaction
        transaction = Journals::JournalInstallmentService.new(data: installment_payload).execute
        response_ok('Data terinput')
      end

      def post_installment_payment_transaction
        transaction = Journals::JournalInstallmentPaymentService.new(data: installment_payment_payload).execute
        response_ok('Data terinput')
      end

      def post_repayment_transaction
        journal = Journals::JournalService.new(data: params, type: 'transaction').execute
        response_ok('Data terinput')
      end

      def post_accelerated_installment_transaction
        transaction = Journals::JournalInstallmentAcceleratedService.new(params).execute
        response_ok('Data terinput')
      end

      def post_electronic_transaction
        transaction = Journal::JournalDisbursementService.new(data: electronic_params).execute
        response_ok('Data terinput')
      end

      def disbursement_payload
        {
          id: params[:id],
          office_id: params[:office_id],
          type: 'credit',
          monthly_fee: params[:monthly_fee].to_i,
          loan_amount: params[:balance].to_i,
          sge: params[:sge],
          office_code: params[:office_code],
          description: params[:description],
          account_id: 1_140_101,
          contract_date: params[:contract_date],
          admin_fee: params[:admin_fee].to_i,
          transaction_type: params[:transaction_type]
        }
      end

      def electronic_params
        {
          id: params[:id],
          office_id: params[:office_id],
          type: 'credit',
          monthly_fee: params[:monthly_fee].to_i,
          loan_amount: params[:balance].to_i,
          sge: params[:sge],
          office_code: params[:office_code],
          description: params[:description],
          account_id: 1_140_101,
          contract_date: params[:contract_date],
          admin_fee: params[:admin_fee].to_i,
          transaction_type: params[:transaction_type]
        }
      end

      def installment_payload
        {
          id: params[:id],
          office_id: params[:office_id],
          monthly_fee: params[:monthly_fee].to_i,
          loan_amount: params[:loan_amount].to_i,
          sge: params[:sge],
          office_code: params[:office_code],
          contract_date: params[:contract_date],
          admin_fee: params[:admin_fee].to_i,
          down_payment: params[:down_payment].to_i,
          monthly_installment: params[:monthly_installment].to_i,
          total_buy_price: params[:total_buy_price].to_i,
          transaction_type: params[:transaction_type]
        }
      end

      def installment_payment_payload
        {
          id: params[:id],
          office_id: params[:office_id],
          sge: params[:sge],
          office_code: params[:office_code],
          contract_date: params[:contract_date],
          fine_amount: params['fine_amount'].to_i,
          installment_amount: params['installment_amount'].to_i,
          installment_fee: params['installment_fee'].to_i,
          transaction_type: params[:transaction_type]
        }
      end

      def notify_hash(status)
        {
          offices: [
            {
              office_id: current_user.office_id.to_s,
              role: 'KU'
            }
          ],
          type: 'siscab',
          subject: "#{status} Kasir",
          body: "#{status} Kasir sudah disetujui",
          url: "#{ENV['SISCAB_URL']}/app/cashflow/all"
        }
      end

      def check_remaining_balance(remaining_balance)
        return remaining_balance - params[:balance].to_i if params[:type] == 'credit'

        remaining_balance + params[:balance].to_i
      end

      def date_params
        @date_before = (params[:date_before] || DateTime.now.end_of_day)
        @date_after = (params[:date_after] || DateTime.now - 1000.years)
      end
    end
  end
end
