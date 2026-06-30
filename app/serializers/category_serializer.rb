class CategorySerializer < ActiveModel::Serializer
  attributes :id, :name, :number, :locked, :url, :accounts

  def url
    "general_ledgers/#{number}/2"
  end

  def set_accounts
    if object.try(:regional_id).nil?
      object.try(:accounts)
    else
      object.try(:accounts).where(regional_id: object.try(:regional_id))
    end
  end

  def accounts
    set_accounts.map do |account|
      account.regional_id = object.try(:regional_id) unless object.try(:regional_id).nil?
      AccountSerializer.new(account, root: false)
    end
  end
end
