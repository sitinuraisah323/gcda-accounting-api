# Non Transactional Item Model
class NonTransactionalItem < ApplicationRecord
  acts_as_paranoid

  validates_presence_of :region_id, :account_id, :region_name
  validates_uniqueness_of :region_id, scope: :non_transactional_id
  belongs_to :non_transactional
  belongs_to :account
end
