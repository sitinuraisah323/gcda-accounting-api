# serializer class for autocomplete outcome categories
class OutcomeCategorySerializer < ActiveModel::Serializer
  attributes :id, :number, :name, :created_at, :updated_at
end
