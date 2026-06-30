class ClosingReport < ApplicationRecord
  acts_as_paranoid
  before_commit :rounding_cash

  attribute :is_approve, default: false
  belongs_to :daily_cash
  has_many :cash_report_items
  accepts_nested_attributes_for :cash_report_items
  validates_presence_of :closing_balance

  def rounding_cash
    return true if is_approve == false

    Cashier::CashRoundingService.new(closing_balance, daily_cash).call
  end
end
