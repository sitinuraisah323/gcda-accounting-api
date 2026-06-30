# serializer class for revenue
class RevenueSerializer < ActiveModel::Serializer
  attributes :id, :unit_office_name, :description, :date, :amount

  def unit_office_name
    object.try(:office_name)
  end

  def date
    return if object.try(:created_at).nil?

    object.try(:created_at).to_date
  end
end
