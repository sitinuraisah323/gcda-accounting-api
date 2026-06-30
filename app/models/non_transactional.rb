# Non Transactional
class NonTransactional < ApplicationRecord
  acts_as_paranoid

  attribute :cash_type, default: :petty_cash

  validates_presence_of :name, :description, :cash_type, :transaction_type, :code
  validates_uniqueness_of :name, :code

  enum transaction_type: [:debit, :credit]
  enum cash_type: [:petty_cash, :operational_cash]

  has_many :non_transactional_items

  accepts_nested_attributes_for :non_transactional_items, allow_destroy: true
end
