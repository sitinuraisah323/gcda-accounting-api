module Cashier
  # Module Balance Reconciliation
  class BalanceReconciliationService
    attr_accessor :daily_cash, :effected_balance

    def initialize(daily_cash)
      @daily_cash = daily_cash
      @effected_balance = effected_balance(@daily_cash.office_id, @daily_cash.date_open)
    end

    def effected_balance(office_id, publish_date)
      journal_entries = JournalEntry.joins(:journal)
                                    .where(journals: { publish_date: publish_date })
                                    .where(office_id: office_id)
                                    .where.not(daily_cash_id: nil)

      cash = journal_entries.where(transaction_type: :debit).sum(:amount) -
             journal_entries.where(transaction_type: :credit).sum(:amount)
      cash.to_f
    end

    def reconcile
      @daily_cash.remaining_balance = @daily_cash.opening_balance + @effected_balance
      @daily_cash.save
    end

    def call
      reconcile
    end
  end
end
