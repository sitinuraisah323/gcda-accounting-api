module Revenues
  # service class for query revenue
  class QueryService
    def initialize(params:)
      @params = params || {}
      @revenues = JournalEntry.all
    end

    def perform
      @revenues = @revenues.where(account_id: account_ids,
                                  transaction_type: 'credit')
      @params[:q].delete(:category_id_eq) if @params[:q].present?
      @revenues.order(created_at: :asc).ransack(@params[:q]).result
    end

    private

    def account_ids
      accounts = Account.where(id: filtered_account_ids)
      return accounts.pluck(:id) if @params[:q].nil? || @params[:q][:category_id_eq].nil?

      accounts.where(id: @params[:q][:category_id_eq]).pluck(:id)
    end

    def filtered_account_ids
      Revenues::QueryCategoryService.new(name: nil).perform.pluck(:id)
    end
  end
end
