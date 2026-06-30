class BankStatement < ApplicationRecord
  acts_as_paranoid

  mount_base64_uploader :attachment, WorkingCapitalRequestUploader
  attr_accessor :office_type

  validates_presence_of :amount, :attachment

  belongs_to :working_capital
  has_one :journal
  accepts_nested_attributes_for :journal
end
