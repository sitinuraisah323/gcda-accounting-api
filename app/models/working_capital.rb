# Working Capital Model
class WorkingCapital < ApplicationRecord
  acts_as_paranoid
  before_create :assign_allowed_offices, :validates_cash_absence
  after_create :generate_code

  attribute :status, default: :draft
  attribute :capital_type, default: :operational
  attribute :cash_from, default: :cash_operational
  
  enum status: [:draft, :waiting_approval, :in_progress, :done, :rejected, :need_confirmation]
  enum capital_type: [:operational, :petty_cash]
  enum cash_from: [:cash_operational, :bank_ho]

  attr_accessor :office_type

  has_many :working_capital_approvals, dependent: :destroy
  has_one :journal
  has_many :bank_statements
  has_one :working_capital_mutation, dependent: :destroy
  accepts_nested_attributes_for :working_capital_approvals
  accepts_nested_attributes_for :bank_statements
  accepts_nested_attributes_for :working_capital_mutation
  mount_base64_uploader :attachment, WorkingCapitalRequestUploader

  def validates_cash_absence
    minimum_cash = 500_000_000 # Change with minimum cash amount
    cash_nominal = DailyCash.where(office_id: requested_office_id).last.remaining_balance
    errors.add(:cash, 'Nominal Kas Belum memenuhi syarat untuk mengajukan Modal Kerja') unless minimum_cash >= cash_nominal
  end

  def assign_approvals
    serv_response = Capital::AssignWorkCapApprovalService.new(office_id: requested_office_id).execute
    # serv_response = if capital_type == :operational
    #                   Capital::AssignWorkCapApprovalService.new(office_id: requested_office_id).execute
    #                 else
    #                   Capital::AssignWorkCapPettyCashApprovalService.new(office_id: requested_office_id, amount: amount).execute
    #                 end
    self.working_capital_approvals_attributes = serv_response[:approvals]
  end

  def assign_allowed_offices
    serv_response = Capital::AssignWorkCapApprovalService.new(office_id: requested_office_id).execute
    # serv_response = if capital_type == :operational
    #                   Capital::AssignWorkCapApprovalService.new(office_id: requested_office_id).execute
    #                 else
    #                   Capital::AssignWorkCapPettyCashApprovalService.new(office_id: requested_office_id, amount: amount).execute
    #                 end
    self.office_allowed = serv_response[:office_allowed]
  end

  def check_status
    working_capital_approvals.find_by(status: :waiting_approval)
  end

  def generate_code
    code = Capital::GenerateCodeService.new(office_id: requested_office_id).execute
    update_columns(code: code['data'])
  end
end
