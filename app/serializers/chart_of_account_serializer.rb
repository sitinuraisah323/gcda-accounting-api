class ChartOfAccountSerializer < ActiveModel::Serializer
  attributes :id, :name, :number, :locked, :url, :categories

  def url
    "general_ledgers/#{number}/1"
  end

  def categories
    object.try(:categories).map do |category|
      category.regional_id = object.try(:regional_id) unless object.try(:regional_id).nil?
      CategorySerializer.new(category, root: false)
    end
  end
end
