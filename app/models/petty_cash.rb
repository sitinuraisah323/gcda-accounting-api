class PettyCash < ApplicationRecord
  acts_as_paranoid

  belongs_to :daily_cash
  has_many :petty_cash_reports

  accepts_nested_attributes_for :petty_cash_reports
end
