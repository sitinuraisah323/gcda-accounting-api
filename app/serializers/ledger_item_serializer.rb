class LedgerItemSerializer < ActiveModel::Serializer
  attributes :id, :publish_date, :debit, :credit, :initial_balance, :after_balance, :description,
             :account_number, :account_name, :ref, :cash_balance, :office_name

  def ref
    object.ref_code
  end

  def office_name
    object.try(:daily_cash).try(:office_name)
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

  def initial_balance
    0
  end

  def after_balance
    0
  end
end
