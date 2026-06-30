# Account Model
class BranchAccountTransactionSerializer < ActiveModel::Serializer
  attributes :id, :transaction_type, :branch_sender_id,
             :branch_sender_name, :branch_receiver_id, :branch_receiver_name, :amount, :description, :petty_cash,
             :unforeseen_expenses, :office_cash, :interest_rate
  has_one :branch_account_sender, only: [:id, :bank_name, :account_name]
  has_one :branch_account_receiver, only: [:id, :bank_name, :account_name]
end
