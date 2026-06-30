class CashReportItem < ApplicationRecord
  acts_as_paranoid

  enum money_type: [:paper, :coin]
  belongs_to :daily_cash, optional: true
  belongs_to :closing_report, optional: true, dependent: :destroy
end
