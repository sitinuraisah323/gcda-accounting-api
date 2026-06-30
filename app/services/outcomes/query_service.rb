module Outcomes
  # service class for query revenue
  class QueryService
    def initialize(params:)
      @params = params || {}
      @outcomes = JournalEntry.all
    end

    def perform
      @outcomes = @outcomes.where(account_id: account_ids,
                                  transaction_type: 'debit')
      @params[:q].delete(:category_id_eq) if @params[:q].present?
      @outcomes.ransack(@params[:q]).result
    end

    private

    def account_ids
      accounts = Account.where(id: filtered_account_ids)
      return accounts.pluck(:id) if @params[:q].nil? || @params[:q][:category_id_eq].nil?

      accounts.where(id: @params[:q][:category_id_eq]).pluck(:id)
    end

    def filtered_account_ids
      Outcomes::QueryCategoryService.new(name: nil).perform.pluck(:id)
    end
  end
end
