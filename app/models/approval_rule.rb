# Approval Model
class ApprovalRule < ApplicationRecord
  include PgSearch
  pg_search_scope :search, against: [:branch_office_name, :user_name],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }
  acts_as_paranoid
  enum role: [:request, :approval]
  validates_uniqueness_of :user_id, scope: :role
  validates_presence_of :user_id, :user_name, :branch_office_id, :branch_office_name, :role
end
