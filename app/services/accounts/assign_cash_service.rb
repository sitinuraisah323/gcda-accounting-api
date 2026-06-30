module Accounts
  # Cash Service
  class AssignCashService
    def initialize
      @cash_accounts = Account.where('number LIKE ?', '111%')
    end

    def convert_account
      @cash_accounts.map do |acc|
        acc.update(is_cash_account: true)
      end
    end

    def mark_entries
      cash_ids = @cash_accounts.pluck(:id)
      entries = JournalEntry.where(account_id: cash_ids)

      entries.map do |entry|
        entry.update(is_cash_entry: true,
                     is_balance_affected: true)
      end
    end
  end
end
