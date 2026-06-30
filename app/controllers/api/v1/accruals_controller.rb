# ledger Controller
module Api
  module V1
    # ledger  Controller
    class AccrualsController < ApplicationController
      before_action :check_office, only: :export
      before_action :set_accruals, only: [:index_ledger_item, :export]

      # GET /ledger
      def index_ledger_item
        @ledgers = @accruals.order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @ledgers = @ledgers.ransack(params[:q]).result
        assign_accrual
        @ledgers = @ledgers.page(params[:page] || 1).per(params[:per_page] || 10)
        serial_ledgers = @ledgers.map { |ledgers| AccrualSerializer.new(ledgers, root: false) }
        response_index(@ledgers, serial_ledgers, index_added_attributes)
      rescue StandardError => e
        response_bad('Unit Belum memiliki akun Pendapatan YMHD')
      end

      def export
        params[:q] ||= {}
        params[:q][:created_at_lteq] = params[:q][:created_at_lteq].to_date.end_of_day if params[:q][:created_at_lteq].present?

        # @accruals = Account.find_by(number: '1160000')
        @ledgers = @accruals.order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @ledgers = @ledgers.ransack(params[:q]).result
        assign_accrual
        respond_to do |format|
          format.xlsx do
            render xlsx: 'cash_book',
                   template: 'xlsx/accrual_report.xlsx.axlsx'
          end
          format.pdf do
            pdf = AccrualPdf.new(@ledgers, @office_name, params, @total_balance,
                                 @total_balance)
            send_data(
              pdf.render,
              filename: 'Pendapatan_YMHD',
              type: 'application/pdf',
              disposition: params.key?(:force_download) ? 'attachment' : 'inline'
            )
          end
        end
      end

      private

      # GET /ledger/1
      def set_accruals
        @accruals = Account.find_by(number: '1160000')
        @accruals = @accruals.journal_entries

        office_ids = current_user.office_type == 'unit' ? current_user.office_id : get_unit_offices(current_user.office_type)
        @accruals = @accruals.where(office_id: office_ids) unless current_user.office_type == 'head'
      end

      def index_added_attributes
        {
          total_balance: @total_balance
        }
      end

      def get_unit_offices(office_type)
        url = "/offices/#{office_type}/#{current_user.office_id}"
        response = get_master(url)
        response.try('offices').map { |office| office['id'] } unless current_user.office_type == 'head'
      end

      def assign_accrual
        debit = @ledgers.where(transaction_type: :debit).sum(:amount)
        credit = @ledgers.where(transaction_type: :credit).sum(:amount)
        @total_balance = debit - credit
      end

      def check_office
        @current_user = current_user
        @office_name = current_user.office_name
      end

      def set_account_number
        if current_user.office_type == 'unit'
          "1_110#{current_user.office_code}".to_i
        else
          "1_110#{params[:office_code] || '000'}".to_i
        end
      end

      def set_ledger
        @ledger = LedgerItem.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end
    end
  end
end
