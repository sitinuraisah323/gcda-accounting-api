# ledger Controller
module Api
  module V1
    # ledger  Controller
    class CashBooksController < ApplicationController
      # skip_before_action :current_user, only: [:export_cash_book, :print_cash_book]
      before_action :check_office, only: [:export_cash_book, :print_cash_book]

      def export_cash_book
        params[:q] ||= {}
        params[:q][:created_at_lteq] = params[:q][:created_at_lteq].to_date.end_of_day if params[:q][:created_at_lteq].present?

        @ledgers = @ledgers.ransack(params[:q]).result
        ledgers_page = @ledgers.page(params[:page] || 1).per(params[:per_page] || 10)
        serial_ledgers = ledgers_page.map { |ledgers| LedgerItemSerializer.new(ledgers, root: false) }

        respond_to do |format|
          format.xlsx do
            render xlsx: 'cash_book',
                   template: 'xlsx/cash_book.xlsx.axlsx'
          end
          format.json do
            response_index(ledgers_page, serial_ledgers)
          rescue StandardError
            response_bad('Master Akun Kas Kantor ini belum di Seting')
          end
        end
      end

      def print_cash_book
        params[:q] ||= {}
        params[:q][:created_at_lteq] = params[:q][:created_at_lteq].to_date.end_of_day if params[:q][:created_at_lteq].present?

        @ledgers = @ledgers.ransack(params[:q]).result
        @ledgers = @ledgers.order(created_at: 'asc')

        respond_to do |format|
          format.pdf do
            pdf = CashBookPdf.new(@ledgers, @office_name, params)
            send_data(
              pdf.render,
              filename: 'CASH-BOOK',
              type: 'application/pdf',
              disposition: params.key?(:force_download) ? 'attachment' : 'inline'
            )
          end
        end
      end

      def list_unit_cashbook
        cashbook = Cashier::CashBookUnitService.new(current_user.office_type, current_user.office_id)
        response_success(cashbook.execute, 'List Cashbook')
      end

      private

      def check_office
        @office_name = current_user.office_name
        @ledgers = LedgerItem
        # @ledgers = @ledgers.where(office_id: current_user.office_id) if current_user.office_type == 'unit'
      end
    end
  end
end
