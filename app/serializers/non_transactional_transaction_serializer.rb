class NonTransactionalTransactionSerializer < ActiveModel::Serializer
  attributes :id, :description, :amount, :office_id, :office_name, :status, :publish_time,
             :non_transactional, :attachment, :coa, :cash_type

  def coa
    object.try(:non_transactional).try(:name)
  end
end
