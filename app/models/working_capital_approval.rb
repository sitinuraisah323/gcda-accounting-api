# Working Capital Approval Model
class WorkingCapitalApproval < ApplicationRecord
  acts_as_paranoid
  after_update :send_notification_approved, if: proc { |obj| obj.approval_status && obj.approval_status == 'approved' }
  after_update :send_notification_rejected, if: proc { |obj| obj.approval_status && obj.approval_status == 'rejected' }
  enum office_type: [:unit, :branch, :area, :region, :head]
  enum approval_status: [:waiting, :approved, :rejected]
  attribute :office_name
  attribute :approval_status, default: :waiting
  attribute :office_type, default: :unit

  belongs_to :working_capital

  validates :office_type, uniqueness: { scope: :working_capital }

  def notification_hash(action)
    roles = %w[KU KS PE]
    {
      offices: roles.map do |role|
                 {
                   office_id: working_capital.requested_office_id,
                   role: role
                 }
               end,
      type: office_type == 'siscab',
      subject: 'Modal Kerja',
      body: "Pengajuan Modal Kerja sudah #{action} oleh #{I18n.t office_type} #{office_name} ",
      url: office_type == "#{ENV['SISCAB_URL']}/app/workcap/all"
    }
  end

  def send_notification_approved
    notify = Notifications::SendNotificationService.new(notification_hash('disetujui'))
    notify.execute
  end

  def send_notification_rejected
    notify = Notifications::SendNotificationService.new(notification_hash('ditolak'))
    notify.execute
  end
end
