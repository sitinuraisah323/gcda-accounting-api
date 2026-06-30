# Head Office Model
class HeadOfficeAccount < ApplicationRecord
  acts_as_paranoid
  include PgSearch
  pg_search_scope :search, against: [:head_office_name, :bank_code, :bank_name, :account_name, :account_number],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }

  validates_presence_of :account_name, :account_number, :bank_code, :bank_name, :head_office_id, :head_office_name
  validates_uniqueness_of :account_number
  has_many :account_transactions
end
