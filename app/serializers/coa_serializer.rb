# COA
class CoaSerializer < ActiveModel::Serializer
  attributes :id, :name, :level, :accounts
  has_many :children
end
