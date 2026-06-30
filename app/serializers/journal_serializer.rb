class JournalSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :publish_date, :journal_entries, :balance_credit, :balance_debit

  def journal_entries
    object.journal_entries.map do |obj|
      {
        account_number: obj.try(:account).try(:account_number),
        account_name: obj.try(:account).try(:item),
        type: obj.try(:transaction_type),
        amount: obj.try(:amount),
        ref_code: obj.try(:ref_code),
        document_number: obj.try(:document_number),
        description: obj.try(:description)
      }
    end
  end

  def balance_credit
    object.journal_entries.credit.sum(:amount)
  end

  def balance_debit
    object.journal_entries.debit.sum(:amount)
  end

  def journal_type
    object.try(:journal_type).try(:name)
  end
end
