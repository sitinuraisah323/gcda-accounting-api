module Cashier
  # Remaining C
  class AddRemainingBalanceService
    def initialize(entries:, reverse: false, opening_balance: 0)
      @entries = reverse ? entries.reverse : entries
      @balance = opening_balance.to_i
    end

    def assign_balance
      @entries.map do |entry|
        amount = entry.transaction_type == 'credit' ? - entry.amount : entry.amount
        @balance += amount
        entry.cash_balance = @balance
        entry
      end
    end

    def call_index
      assign_balance
      @entries = Kaminari.paginate_array(@entries)
    end

    def call_report
      assign_balance
      @entries
    end
  end
end
