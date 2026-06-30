# Account Model
class AccountTransactionSerializer < ActiveModel::Serializer
  attributes :id, :transaction_type, :branch_office_id, :branch_office_name, :head_office_id, :head_office_name,
             :amount, :description, :petty_cash, :unforeseen_expenses, :office_cash, :interest_rate
  has_one :branch_office_account, only: [:id, :bank_name, :account_name]
  has_one :head_office_account, only: [:id, :bank_name, :account_name]
end
