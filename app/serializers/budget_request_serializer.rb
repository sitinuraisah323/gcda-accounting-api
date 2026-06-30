# Budget Request Serializer
class BudgetRequestSerializer < ActiveModel::Serializer
  attributes :id, :code, :nominal, :request_date, :description, :attachment, :branch_office_name,
             :requested_user_name, :status, :approved_by_user_name, :approved_at, :budget_request_type, :rejected_by_id,
             :rejected_by_name, :rejection_reason
end
