class NonTransactionalTransaction < ApplicationRecord
  acts_as_paranoid
  
  belongs_to :non_transactional
  
  enum status: [:draft, :rejected, :published]
  enum cash_type: [:petty_cash, :operational_cash]
  
  attribute :status, default: :draft
  attribute :cash_type, default: :petty_cash

  mount_base64_uploader :attachment, NonTransactionalTransactionUploader
end
