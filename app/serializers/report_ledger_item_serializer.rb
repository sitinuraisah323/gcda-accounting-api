# serializer class for report ledger items
class ReportLedgerItemSerializer < ActiveModel::Serializer
  attributes :id, :unit_name, :regional_name, :ref_code, :publish_date, :publish_month, :publish_year,
             :description, :debit, :credit

  def publish_date
    object.try(:created_at)
  end

  def publish_month
    publish_date.strftime('%B')
  end

  def publish_year
    publish_date.strftime('%Y')
  end

  def unit_name
    object.try(:office_name)
  end

  def debit
    return 0 if object.transaction_type == 'credit'

    object.amount
  end

  def credit
    return 0 if object.transaction_type == 'debit'

    object.amount
  end
end
