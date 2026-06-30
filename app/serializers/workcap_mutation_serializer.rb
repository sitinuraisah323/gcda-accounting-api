class WorkcapMutationSerializer < ActiveModel::Serializer
  attributes :id, :working_capital_id, :status, :sender_attachment, :recipient_attachment, :sender_office_name, :receiving_office_name,
             :mutate_by_name, :receive_by_name, :publish_date, :transfer_method, :mutation_type, :amount, :is_mandating

  def is_mandating
    object.try(:office_id) == object.try(:sender_office_id) && object.try(:status) == 'mandating'
  end

  def amount
    object.try(:working_capital).try(:amount)
  end
end
