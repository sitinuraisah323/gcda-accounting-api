# Approval Serializer
class ApprovalRuleSerializer < ActiveModel::Serializer
  attributes :id, :user_id, :user_name, :branch_office_id, :branch_office_name, :role
end
