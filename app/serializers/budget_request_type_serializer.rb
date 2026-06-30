# Budget Serailizer
class BudgetRequestTypeSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :status
  has_one :coa
  has_many :budget_requests
end
