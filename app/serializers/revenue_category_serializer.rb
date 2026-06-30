# serializer class for autocomplete revenue categories
class RevenueCategorySerializer < ActiveModel::Serializer
  attributes :id, :number, :name, :created_at, :updated_at
end
