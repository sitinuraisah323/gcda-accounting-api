# Daily Cash
class DailyCash < ApplicationRecord
  acts_as_paranoid

  scope :approved, -> { where(cashier_status: true) }
  scope :not_today, -> { where.not(date_open: Date.today) }

  has_one :closing_report
  has_one :petty_cash
  has_many :cash_report_items
  has_many :ledger_items
  has_many :journal_entries

  attribute :status, default: true

  accepts_nested_attributes_for :closing_report
  accepts_nested_attributes_for :cash_report_items
  accepts_nested_attributes_for :ledger_items
  accepts_nested_attributes_for :petty_cash

  validates_uniqueness_of :date_open, scope: :office_id, message: 'Kasir sudah dibuka hari ini'
  validates_presence_of :opening_balance

  def force_open
    closing_report.destroy
    self.status = true
    cashier_status = true
  end
end
