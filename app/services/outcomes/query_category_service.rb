module Outcomes
  # service class for query categories
  class QueryCategoryService
    def initialize(name:)
      @name = name
      @parent = Category.where(name: 'Beban').last
    end

    def perform
      category_outcomes = Category.where(parent_id: @parent.id)
      accounts = Account.where(category_id: category_outcomes.pluck(:id))
      filter_name(accounts)
    end

    def filter_name(accounts)
      return accounts if @name.blank?

      accounts.where('item ilike ?', "%#{@name}%")
    end
  end
end
