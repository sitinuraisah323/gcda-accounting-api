module Dashboards
  class CustomerService
    def initialize(office_id:, _office_type: 'unit')
      office_filter = if _office_type == 'unit'
                        'office_id'
                      else
                        "#{_office_type}_id"
                      end
      @transaction_weekly_dpd = PawnTransaction.where('due_date <= ?', Date.today + 7.day)
      @transaction_weekly_dpd = @transaction_weekly_dpd.where("#{office_filter} = ?", office_id)
      @transaction_dpd = PawnTransaction.where('due_date <= ?', Date.today)
      @transaction_dpd = @transaction_dpd.where("#{office_filter} = ?", office_id)
    end

    def customers_dpd; end

    def customers_dpd_on_a_week; end

    def transactions_dpd
      @transaction_dpd
    end

    def transactions_dpd_on_a_week
      @transaction_weekly_dpd
    end

    def execute; end
  end
end
