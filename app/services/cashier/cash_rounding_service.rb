module Cashier
  class CashRoundingService
    def initialize(rounded_amount, cash)
      @cash = cash
      @regional_id = Helpers::CodeSetterService.new(@cash.office_id).call_region_id
      @different = rounded_amount - @cash.remaining_balance
      @accounts = []
      cash_account = @cash.office_code.nil? ? '1110001' : "1110#{@cash.office_code}"
      @accounts.push find_account(cash_account)
      @accounts.push find_account('6110114')
      @accounts.reverse if @different.negative?
    end

    def find_account(number)
      regional_id = @regional_id['$oid'] || @regional_id
      Account.find_by(regional_id: regional_id, number: number).try(:id)
    end

    def entry_hash
      {
        name: "Pembulatan selisih Kas #{@cash.date_open.strftime('%d %b %Y')}",
        description: "Pembulatan selisih Kas #{@cash.office_name} #{@cash.date_open.strftime('%d %b %Y')}",
        publish_date: @cash.date_open,
        journal_entries_attributes: @accounts.map.with_index do |account, idx|
          {
            account_id: account,
            amount: @different.to_i,
            office_code: @cash.office_code,
            transaction_type: idx.zero? ? 'debit' : 'credit',
            description: "Pembulatan #{@cash.date_open.strftime('%d %b %Y')} Unit #{@cash.office_name}",
            ref_code: @cash.date_open.strftime('%d %b %Y'),
            office_id: @cash.office_id
          }
        end
      }
    end

    def call
      return true if @different.zero?

      journal = Journal.new(entry_hash)
      journal.save
    end
  end
end
