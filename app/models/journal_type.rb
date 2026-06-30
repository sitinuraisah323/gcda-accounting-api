class JournalType < ApplicationRecord
  include PgSearch
  pg_search_scope :search, against: [:item],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }
  acts_as_paranoid
  has_many :journal_types

  validates_uniqueness_of :name, :prefix
end
