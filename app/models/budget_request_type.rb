# Budge Model
class BudgetRequestType < ApplicationRecord
  include PgSearch
  pg_search_scope :search, against: [:name],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }
  acts_as_paranoid
  validates_presence_of :name, :coa
  validates_uniqueness_of :name
  belongs_to :coa
  has_many :budget_requests
end
