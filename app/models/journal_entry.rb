class JournalEntry < ApplicationRecord
  acts_as_paranoid
  before_create :assign_office_id, :assign_office_information
  after_create :update_cash, :update_rounding_cash, :update_petty_cash

  enum transaction_type: [:credit, :debit]
  enum cash_type: [:operational, :petty_cash]
  
  scope :debit, -> { where(transaction_type: :debit) }
  scope :credit, -> { where(transaction_type: :credit) }

  attribute :transaction_type, default: :debit
  attribute :account_id
  attribute :amount
  attribute :description
  attribute :unit_description
  attribute :cash_type, default: :operational
  attr_accessor :office_code, :cash_balance

  belongs_to :journal
  belongs_to :account
  belongs_to :daily_cash, optional: true

  def revert_transaction
    self.transaction_type = if transaction_type == 'credit'
                              'debit'
                            else
                              'credit'
                            end
  end

  validates_presence_of :journal, :account, :amount, :transaction_type

  def assign_office_id
    return unless office_id.nil?

    self.office_id = journal.office_id
  end

  def assign_office_information
    return if office_id.nil?

    self.attributes = JournalEntries::OfficeInformationService.new(office_id: office_id)
                                                              .perform
  end

  def cash_account
    operational_cash_numbers = Account.where('name ilike ?', '%- Kas Operasional -%').pluck(:number)
    office_code.nil? ? operational_cash_numbers : ["1110#{office_code}"]
  end

  def petty_cash_account
    ["1110000#{office_code}"]
  end

  def update_cash
    return unless cash_account.include?(account.number)

    balance = transaction_type == 'credit' ? -amount.to_i : amount.to_i
    cash = DailyCash.where(office_id: office_id).last
    update(daily_cash: cash)
    cash.update(remaining_balance: cash.remaining_balance + balance)
  end

  def update_petty_cash
    return unless petty_cash_account.include?(account.number.to_s)

    balance = transaction_type == 'credit' ? -amount.to_i : amount.to_i
    cash = PettyCash.where(office_id: office_id).last
    cash.update(remaining_balance: cash.remaining_balance + balance)
  end

  def update_rounding_cash
    return unless description.include?('Pembulatan')
    return if daily_cash.nil?
    return if created_at <= daily_cash.date_open.end_of_day

    update_columns(created_at: daily_cash.date_open.end_of_day)
  end
end
