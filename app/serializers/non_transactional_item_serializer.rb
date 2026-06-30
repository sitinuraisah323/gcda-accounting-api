# Serializer
class NonTransactionalItemSerializer < ActiveModel::Serializer
  attributes :id, :region_name, :region_id, :account_id, :account_name

  def account_name
    object.try(:account).try(:name)
  end
end
