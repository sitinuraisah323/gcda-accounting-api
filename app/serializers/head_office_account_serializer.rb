# Head Office Serializer
class HeadOfficeAccountSerializer < ActiveModel::Serializer
  attributes :id, :bank_code, :bank_name, :account_name, :account_number, :head_office_id, :head_office_name
end
