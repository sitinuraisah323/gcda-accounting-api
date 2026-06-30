# Branch Office Account Model
class BranchOfficeAccount < ApplicationRecord
  acts_as_paranoid
  include PgSearch
  pg_search_scope :search, against: [:branch_office_name, :bank_code, :bank_name, :account_name, :account_number],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }

  validates_presence_of :account_name, :account_number, :bank_code, :bank_name, :branch_office_id, :branch_office_name
  validates_uniqueness_of :account_number
  has_many :account_transactions
  has_many :branch_account_transactions
end
