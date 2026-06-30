class DetailNonTransactionalSerializer < ActiveModel::Serializer
  attributes :id, :description, :document_number, :non_transactional, :number, :amount, :office_id, :office_name, :branch_id, :area_id, :region_id, :publish_time, :status, :attachment, :created_by_id, :updated_by_id, :deleted_by_id, :deleted_at, :created_at, :updated_at, :non_transactional_items

  def non_transactional_items
    items = object.try(:non_transactional).try(:non_transactional_items)

    items.map do |item|
      {
        id: item.id,
        non_transactional_id: item.non_transactional_id,
        account_id: item.account_id,
        region_id: item.region_id,
        region_name: item.region_name
      }
    end
  end
end
