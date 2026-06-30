class AccrualSerializer < ActiveModel::Serializer
  attributes :id, :publish_date, :debit, :credit, :description,
             :account_number, :account_name, :ref

  def ref
    object.ref_code
  end

  def publish_date
    object.try(:created_at)
  end

  def account_name
    object.try(:account).try(:item)
  end

  def account_number
    object.try(:account).try(:account_number)
  end

  def debit
    object.try(:transaction_type) == 'debit' ? object.try(:amount) : 0
  end

  def credit
    object.try(:transaction_type) == 'credit' ? object.try(:amount) : 0
  end
end
