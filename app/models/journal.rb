class Journal < ApplicationRecord
  acts_as_paranoid
  before_create :publish_date_confirmation
  before_create :assign_office_id
  after_create :update_dashboard
  scope :date_filter, -> { where('publish_date <= ?', DateTime.now) }

  attribute :office_id
  attr_accessor :petty_cash_entries_attributes, :ref_code

  has_many :journal_entries
  has_one :transaction_container
  belongs_to :working_capital, optional: true
  accepts_nested_attributes_for :journal_entries
  accepts_nested_attributes_for :transaction_container

  def assign_office_id
    return unless office_id.nil?

    self.office_id = journal_entries.last.office_id
  end

  def publish_date_confirmation
    return unless publish_date.nil?

    self.publish_date = Date.today
  end

  def assign_petty_cash_attributes
    validate_petty_cash_attributes
    self.journal_entries_attributes = petty_cash_entries_attributes.push(petty_cash_hash)
  end

  def petty_cash_hash
    {
      account_id: Account.find_by(account_number: 1_111_000_002).try(:id), # Change With Petty Cash Account
      amount: @debit - @credit,
      transaction_type: :credit,
      description: description,
      office_id: office_id,
      ref_code: ref_code || ''
    }
  end

  def validate_petty_cash_attributes
    @debit = 0
    @credit = 0
    petty_cash_entries_attributes.each do |entry|
      @debit += entry[:amount] if entry[:transaction_type] == 'debit'
      @credit += entry[:amount] if entry[:transaction_type] == 'credit'
    end

    raise StandardError, 'Saldo Petty Cash Tidak Cukup' if (check_petty_cash_balance - (@debit - @credit)).negative?
  end

  def check_petty_cash_balance
    petty_cash_account = Account.find_by(account_number: 1_111_000_002) # Change Account number to petty cash number
    entries = petty_cash_account.journal_entries.where(office_id: office_id)
    debit = entries.where(transaction_type: :debit).sum(:amount)
    credit = entries.where(transaction_type: :credit).sum(:amount)
    debit - credit
  end

  def update_dashboard
    # hardcode: add/change account here
    accounts = [4_120_000_101, 4_110_000_101, 1_190_000_101]
    journal_entries.each do |je|
      next unless accounts.include? je.account.account_number

      dashboards = Dashboard.find_or_create_by(date: publish_date)
      income = je.transaction_type == 'credit' ? -je.amount.to_f : je.amount.to_f
      dashboards.update_attributes({
                                     'os_income' => dashboards['os_income'].to_f + income,
                                     'month' => publish_date.strftime('%Y-%m'),
                                     'office_id' => office_id
                                   })
    end
  end
end
