class LedgerItem < ApplicationRecord
  acts_as_paranoid

  enum balance_type: [:credit, :debit]
  belongs_to :daily_cash
  belongs_to :account
end
