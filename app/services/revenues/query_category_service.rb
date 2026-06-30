module Revenues
  # service class for query categories
  class QueryCategoryService
    def initialize(name:)
      @name = name
      @parent = Category.where(name: 'Pendapatan').last
    end

    def perform
      category_revenues = Category.where(parent_id: @parent.id)
      accounts = Account.where(category_id: category_revenues.pluck(:id))
      filter_name(accounts)
    end

    def filter_name(accounts)
      return accounts if @name.blank?

      accounts.where('item ilike ?', "%#{@name}%")
    end
  end
end
