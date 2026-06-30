class WorkingCapitalIndexSerializer < ActiveModel::Serializer
  attributes :id, :capital_type, :requested_office_id, :requested_office_name, :requested_office_name, :amount, :status, :approved_amount,
             :sender_attachment, :created_at, :updated_at

  def approved_amount
    object.try(:working_capital_mutation).try(:amount)
  end

  def sender_attachment
    object.try(:working_capital_mutation).try(:sender_attachment)
  end
end
