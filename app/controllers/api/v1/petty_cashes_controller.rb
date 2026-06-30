# petty_cashes Controller
module Api
  module V1
    # petty_cashes  Controller
    class PettyCashesController < ApplicationController
      skip_before_action :current_user, only: :autocomplete

      # GET /petty_cashes
      def index
        petty_cash_account = Account.find_by(account_number: 1_111_000_002) # Change with petty cash Account Number
        @ledgers = petty_cash_account.journal_entries.where(office_id: current_user.office_id)
                                     .page(params[:page] || 1).per(params[:per_page] || 10)
                                     .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        filter_before_date(params[:date_before])
        filter_after_date(params[:date_after])
        serial_ledgers = @ledgers.map { |ledgers| LedgerItemSerializer.new(ledgers, root: false) }
        response_index(@ledgers, serial_ledgers, { balance: check_petty_cash_balance })
      rescue StandardError
        response_bad('Ada kesalahan pada Sistem, silahkan hubungi admin')
      end

      def autocomplete
        accounts_exc = []
        if params.key?(:exclude)
          params[:exclude].each do |obj|
            accounts_exc.push(Account.find_by(account_number: obj))
          end
        end

        accounts_exc.push(Account.find_by(account_number: 1_111_000_002)) # Change With Petty Cash Account Number
        accounts = Account.where('item ILIKE ?', "%#{params[:query]}%")
                          .order(account_number: :asc)
                          .limit(10)
        response_success(accounts - accounts_exc, 'Data Ditemukan')
      end

      # GET /petty_cashes/1

      def create
        petty_cash = Journal.new(journal_params.merge(created_by_id: current_user.id, office_id: current_user.office_id))
        petty_cash.assign_petty_cash_attributes
        petty_cash_serializer = JournalSerializer.new(petty_cash, root: false)

        if petty_cash.save
          response_created(petty_cash_serializer, 'Data Jurnal Tersimpan')
        else
          response_error(petty_cash, 'Data Jurnal Gagal Tersimpan')
        end
      rescue StandardError
        response_bad('Ada kesalahan pada Sistem, silahkan hubungi admin')
      end

      # POST /petty_cashes
      private

      def filter_before_date(date_before)
        return if date_before.nil?

        @ledgers = @ledgers.where('created_at >= ?', date_before.to_date.beginning_of_day)
      end

      def filter_after_date(date_after)
        return if date_after.nil?

        @ledgers = @ledgers.where('created_at <= ?', date_after.to_date.end_of_day)
      end

      def check_petty_cash_balance
        petty_cash_account = Account.find_by(account_number: 1_111_000_002) # Change Account number to petty cash number
        entries = petty_cash_account.journal_entries.where(office_id: current_user.office_id)
        debit = entries.where(transaction_type: :debit).sum(:amount)
        credit = entries.where(transaction_type: :credit).sum(:amount)
        debit - credit
      end

      # Only allow a trusted parameter "white list" through.
      def journal_params
        params.require(:petty_cash).permit(:name, :description, :publish_date, petty_cash_entries_attributes:
          [:account_id, :amount, :transaction_type, :description, :office_id, :ref_code])
      end
    end
  end
end
