module Accounts
  # clone COA from GCDA service
  class CloneAccountService
    def initialize(reg_code:, reg_id:, name:)
      @reg_code = reg_code
      @reg_id = reg_id
      @accounts = Account.where(code: '01').where.not('number ILIKE ?', '1110%')
      @name = name
    end

    def call
      @accounts.each do |account|
        new_account = account.dup
        new_account.code = @reg_code
        new_account.regional_id = @reg_id
        next if account.item.nil?

        new_account.item = account.item.gsub('GCDA', @name)
        next if account.name.nil?

        new_account.name = account.name.gsub('GCDA', @name)
        new_account.save
      end
    end
  end
end
