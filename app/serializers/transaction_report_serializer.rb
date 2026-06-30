# Account Model
class TransactionReportSerializer < ActiveModel::Serializer
  attributes :id, :description, :number
end
