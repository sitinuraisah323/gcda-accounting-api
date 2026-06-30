module Cashier
  class FixingDailyCashService
    def initialize(office_id:, start_date:)
      @daily_cash = DailyCash.where(office_id: office_id)
                             .where('date_open >= ?', start_date)
                             .order(:date_open)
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

    def execute
      balance = @daily_cash.first.opening_balance.to_f
      @daily_cash.each do |daily_cash|
        daily_cash.opening_balance = balance
        daily_cash.remaining_balance = balance + effected_balance(daily_cash.office_id, daily_cash.date_open)
        daily_cash.save

        balance = daily_cash.remaining_balance.to_f
      end
    end
  end
end
