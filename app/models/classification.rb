class Classification < ApplicationRecord
  acts_as_paranoid

  attribute :name
  attribute :prefix
  attribute :prefix_count
  attribute :locked

  validates_uniqueness_of :prefix, :name

  has_many :sub_classifications
end
