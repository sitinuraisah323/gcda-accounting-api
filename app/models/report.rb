# Report Model
class Report < ApplicationRecord
  acts_as_paranoid
  has_many :report_coas, dependent: :destroy
  accepts_nested_attributes_for :report_coas, allow_destroy: true
end
