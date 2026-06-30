class JournalTypeSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :prefix
end
