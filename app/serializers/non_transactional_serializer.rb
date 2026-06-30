# Serializer
class NonTransactionalSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :code, :transaction_type, :cash_type

  has_many :non_transactional_items
end
