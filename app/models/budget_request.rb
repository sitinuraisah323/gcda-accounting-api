# Budget Request Model
class BudgetRequest < ApplicationRecord
  include PgSearch
  include Rails.application.routes.url_helpers
  pg_search_scope :search, against: [:code, :requested_user_name, :branch_office_name],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }
  acts_as_paranoid
  enum status: [:in_progress, :received, :approved, :rejected, :not_accepted, :cancelled]

  attribute :nominal
  attribute :budget_request_type_id
  attribute :request_date
  attribute :requested_user_name
  attribute :requested_user_id
  attribute :status, default: :in_progress
  attribute :office_name
  attribute :office_id
  attribute :description
  attribute :approved_by_user_id
  attribute :approved_by_user_name
  attribute :approved_at
  attribute :rejection_reason
  attribute :rejected_by_id
  attribute :rejected_by_name

  mount_base64_uploader :attachment, BudgetRequestUploader
  belongs_to :budget_request_type
  validates_uniqueness_of :code
end
