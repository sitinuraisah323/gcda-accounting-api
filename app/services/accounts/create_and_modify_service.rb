module Accounts
  # service class for create and modify service
  class CreateAndModifyService
    def initialize(data:)
      @data = data
    end

    def execute
      account = find_or_create_account
      return false if account.nil?

      account.attributes = account_params
      account.save!
    end

    private

    def item
      "#{@data['regional_name']} - Kas Operasional - #{@data['name']} (#{@data['code']})"
    end

    def category
      Category.where(name: 'Aset Lancar').last
    end

    def find_or_create_account
      Account.find_or_create_by(number: "1110#{@data['code']}".to_i,
                                category: category,
                                item: item, code: @data['code'])
    end

    def account_params
      { account_number: "1110#{@data['code']}".to_i,
        item: item,
        name: item,
        number: "1110#{@data['code']}",
        regional_id: @data['regional_id'],
        code: @data['regional_code'] }
    end
  end
end
