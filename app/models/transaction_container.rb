class TransactionContainer < ApplicationRecord
  belongs_to :journal
  validates_uniqueness_of :transaction_id
end
