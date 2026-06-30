module Cashier
  # Resolve Cashier
  class ResolveCashierService
    attr_accessor :cashier, :cash_entries

    def initialize(daily_cash)
      @cashier = daily_cash
      @cash_entries = JournalEntry.where(office_id: @cashier.try(:office_id), created_at: @cashier.try(:date_open).all_day)
      @cash_entries = @cash_entries.joins(:account)
    end

    def call; end
  end
end
