module Cashier
  class StoreReportService
    def initialize(data:)
      @report = DailyCash.find_by(date_open: Date.today, status: true, office_id: data[:office_id])
      after_balance = if data[:type] == 'credit'
                        @report.remaining_balance - data[:balance].to_i
                      else
                        @report.remaining_balance + data[:balance].to_i
                      end
      @data = {
        initial_balance: @report.remaining_balance,
        after_balance: after_balance,
        balance_type: data[:type],
        balance: data[:balance],
        ref: data[:sge],
        office_id: data[:office_id],
        office_name: data[:office_name],
        description: data[:description],
        account_id: find_account_id(data[:account_id])
      }
    rescue StandardError => e
      Rails.logger.info e
    end

    def find_account_id(number)
      Account.find_by(account_number: number).try(:id)
    end

    def execute
      return 'close' if @report.nil?

      return 'minus' if @data[:after_balance].negative?

      @report.update(remaining_balance: @data[:after_balance],
                     ledger_items_attributes: [@data])
    end
  end
end
