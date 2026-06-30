# serializer class for outcome
class OutcomeSerializer < ActiveModel::Serializer
  attributes :id, :unit_office_name, :description, :unit_description, :date, :amount

  def unit_office_name
    object.try(:office_name)
  end

  def date
    return if object.try(:created_at).nil?

    object.try(:created_at).to_date
  end
end
