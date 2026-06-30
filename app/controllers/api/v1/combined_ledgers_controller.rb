# ledger Controller
module Api
  module V1
    # ledger  Controller
    class CombinedLedgersController < ApplicationController
      before_action :set_ledger, only: :show_ledger_item
      before_action :check_office, only: [:export, :index_ledger_item]

      # GET /ledger
      def index_ledger_item
        start_date = params[:q][:created_at_gteq].to_date
        end_date = params[:q][:created_at_lteq].to_date

        cash_accounts = Account.where(account_number: set_account_number).ids
        journal_entries = JournalEntry.joins(:journal).where(account_id: cash_accounts)
        @ledgers = journal_entries.where('journals.publish_date between ? and ?', start_date, end_date)
                                  .order('journal_entries.created_at desc')

        if @ledgers.present?
          assign_cashier
        else
          assign_cashier_nothing_transactions
        end

        @ledgers = Cashier::AddRemainingBalanceService.new(entries: @ledgers, opening_balance: opening_balance).call_index
        @ledgers = @ledgers.page(params[:page] || 1).per(params[:per_page] || 10)
        serial_ledgers = @ledgers.map { |ledgers| LedgerItemSerializer.new(ledgers, root: false) }
        response_index(@ledgers, serial_ledgers, index_added_attributes)
      rescue StandardError
        response_bad('Unit Belum Memiliki Akun Pettycash / Belum Aktif')
      end

      def reports
        ordered = "#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}"
        @ledgers = JournalEntry.where.not(daily_cash_id: nil).order(ordered)
                               .ransack(params[:q]).result
                               .page(params[:page] || 1).per(params[:per_page] || 10)
        serial_ledgers = @ledgers.map { |ledgers| ReportLedgerItemSerializer.new(ledgers, root: false) }
        response_index(@ledgers, serial_ledgers)
      end

      def export_report
        params[:q] ||= {}
        params[:q][:created_at_lteq] = params[:q][:created_at_lteq].to_date.end_of_day if params[:q][:created_at_lteq].present?
        ordered = "#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}"
        @ledgers = JournalEntry.where.not(daily_cash_id: nil)
                               .where.not(office_id: nil)
                               .order(ordered)
                               .ransack(params[:q]).result
        filename = "Buku Kas Unit #{params[:q][:created_at_lteq].to_date} -  #{params[:q][:created_at_gteq].to_date}"
        respond_to do |format|
          format.xlsx do
            render xlsx: filename, template: 'xlsx/cash_book_report.xlsx.axlsx'
          end

          format.pdf do
            pdf = CashBookReportPdf.new(@ledgers, params)
            send_data(pdf.render, filename: filename, type: 'application/pdf',
                                  disposition: params.key?(:force_download) ? 'attachment' : 'inline')
          end
        end
      end

      def export
        start_date = params[:q][:created_at_gteq].to_date
        end_date = params[:q][:created_at_lteq].to_date

        cash_accounts = Account.where(account_number: set_account_number).ids
        journal_entries = JournalEntry.joins(:journal).where(account_id: cash_accounts)
        @ledgers = journal_entries.where('journals.publish_date between ? and ?', start_date, end_date)
                                  .order('journal_entries.created_at desc')
        if @ledgers.present?
          assign_cashier
        else
          assign_cashier_nothing_transactions
        end
        
        @new_ledgers = Cashier::AddRemainingBalanceService.new(entries: @ledgers, reverse: true, opening_balance: opening_balance).call_report
        respond_to do |format|
          format.xlsx do
            render xlsx: "Buku Cash Gabungan Unit #{current_user.office_name} #{params[:q][:created_at_lteq].to_date} -  #{params[:q][:created_at_gteq].to_date}",
                   template: 'xlsx/general_book.xlsx.axlsx'
          end
          format.pdf do
            pdf = if @ledgers.present?
                    GeneralCashBookPdf.new(@new_ledgers, @ledgers, @beginning_cash.try(:office_name), params, opening_balance,
                                    closing_balance)
                  else
                    GeneralCashBookPdf.new(@new_ledgers, @ledgers, @open.try(:office_name), params, opening_balance,
                                    closing_balance)
                  end
            send_data(
              pdf.render,
              filename: "Buku Petty Cash Unit #{current_user.office_name} / #{params[:q][:created_at_lteq]} ",
              type: 'application/pdf',
              disposition: params.key?(:force_download) ? 'attachment' : 'inline'
            )
          end
        end
      end

      # GET /ledger/1
      def show_ledger_item
        ledger_serial = LedgerItemSerializer.new(@ledger)
        response_success(ledger_serial, 'Data Ditemukan')
      end

      private

      def index_added_attributes
        {
          opening_balance: opening_balance,
          remaining_balance: closing_balance,
          cashier_date: @closing_cash.try(:date_open),
          cashier_status: @closing_cash.try(:status)
        }
      end

      def assign_cashier        
        @beginning_cash = DailyCash.find_by(office_code: @office_code, date_open: @ledgers.last.journal.publish_date)
        @beginning_petty_cash = @beginning_cash.petty_cash
        @closing_cash = DailyCash.find_by(office_code: @office_code, date_open: @ledgers.first.journal.publish_date)
        @closing_petty_cash = @closing_cash.petty_cash
        @cashier = DailyCash.where(office_code: @office_code).last
      end

      def assign_cashier_nothing_transactions
        @open = DailyCash.where(office_code: @office_code).last
        @open_petty_cash = @open.petty_cash
        get_close = DailyCash.where(office_code: @office_code).joins(:closing_report).last
        @close = ClosingReport.where(daily_cash_id: get_close.id)
        @kasir = DailyCash.where(office_code: @office_code).last.petty_cash
      end

      def check_office
        @current_user = current_user
        @office_name = ''
        @office_code = if current_user.office_type == 'unit'
                         current_user.office_code
                       else
                         params[:office_code]
                       end
      end

      def set_account_number
        if current_user.office_type == 'unit'
          ["1_110_000#{current_user.office_code}".to_i, "1_110#{current_user.office_code}".to_i]
        else
          ["1_110_000#{params[:office_code] || '000'}".to_i, "1_110#{params[:office_code] || '000'}".to_i]
        end
      end

      def opening_balance
        @beginning_cash.try(:opening_balance).to_i + @beginning_petty_cash.try(:opening_balance).to_i
      end

      def closing_balance
        @beginning_cash.try(:remaining_balance).to_i + @beginning_petty_cash.try(:remaining_balance).to_i
      end

      def set_ledger
        @ledger = LedgerItem.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end
    end
  end
end
