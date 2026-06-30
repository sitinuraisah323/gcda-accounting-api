# Serializer
class TransactionDpdSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :coa
  def coa
    object.report_coas.map do |per|
      { name: per.name.nil? ? per.coa.name : per.name,
        id: per.coa.id,
        level: per.coa.level,
        parent_id: per.coa.parent_id,
        account: [] }
    end
  end
end
