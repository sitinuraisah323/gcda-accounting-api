# Branch Account Model
class BranchAccountTransaction < ApplicationRecord
  acts_as_paranoid
  include PgSearch
  pg_search_scope :search, against: [:branch_sender_name, :branch_receiver_name],
                           using: {
                             tsearch: {
                               prefix: true
                             }
                           }
  validates_presence_of :branch_account_sender, :branch_account_receiver, :amount, :petty_cash, :unforeseen_expenses,
                        :office_cash, :interest_rate
  belongs_to :branch_account_sender, class_name: 'BranchOfficeAccount'
  belongs_to :branch_account_receiver, class_name: 'BranchOfficeAccount'
  validate :detail

  def detail
    errors.add(:peruntukan, 'Peruntukan tidak valid') if (petty_cash + unforeseen_expenses + office_cash) == amount
  end
end
