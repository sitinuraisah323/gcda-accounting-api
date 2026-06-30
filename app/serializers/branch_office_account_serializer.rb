# Branch Office Account Serializer
class BranchOfficeAccountSerializer < ActiveModel::Serializer
  attributes :id, :bank_code, :bank_name, :account_name, :account_number, :branch_office_id, :branch_office_name
end
