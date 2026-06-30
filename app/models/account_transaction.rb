# Account Model
class AccountTransaction < ApplicationRecord
  acts_as_paranoid
  include PgSearch
  pg_search_scope :search, against: [:head_office_name, :branch_office_name],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }
  validates_presence_of :branch_office_name, :head_office_name, :amount, :petty_cash, :unforeseen_expenses, :office_cash,
                        :interest_rate
  belongs_to :head_office_account
  belongs_to :branch_office_account
  validate :detail

  def detail
    errors.add(:peruntukan, 'Peruntukan tidak valid') if (petty_cash + unforeseen_expenses + office_cash) == amount
  end
end
