# Account Serialezer
class AccountAutocompliteSerializer < ActiveModel::Serializer
  attributes :id, :office_code, :account_number, :item, :sub_classification_id, :locked, :name, :number, :category_id, :created_by_id, :updated_by_id, :deleted_by_id, :deleted_at, :created_at,
             :updated_at

  # @office_code = ''
  # def initialize (office_code)
  #   @office_code = office_code
  # end
end
