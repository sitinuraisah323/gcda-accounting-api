class WorkingCapitalMutation < ApplicationRecord
  acts_as_paranoid

  after_create :send_notification_on_create
  after_update :send_notification_on_approve, if: proc { |obj| obj.status && obj.status == 'waiting' }

  attribute :amount
  attribute :sender_office_id
  attribute :sender_office_name, default: 'GHA'
  attribute :sender_office_code, default: '00'
  attribute :receiving_office_id
  attribute :receiving_office_name
  attribute :mutate_by_id
  attribute :mutate_by_name
  attribute :receive_by_id
  attribute :receive_by_name
  attribute :publish_date
  attribute :mutation_type
  attribute :transfer_method
  attribute :sender_attachment
  attribute :recipient_attachment
  attribute :status
  attr_accessor :office_id

  belongs_to :working_capital

  mount_base64_uploader :sender_attachment, WorkingCapitalRequestUploader
  mount_base64_uploader :recipient_attachment, WorkingCapitalRequestUploader

  enum mutation_type: [:unit_to_unit, :head_to_unit]
  enum transfer_method: [:bank, :direct]
  enum status: [:mandating, :waiting, :done]

  def notification_hash
    {
      offices: [
        {
          office_id: @office_id,
          role: 'KU'
        }
      ],
      type: 'siscab',
      subject: 'Pengiriman Modal Kerja',
      body: @msg_body,
      url: 'app/workcap/workcap-mutation'
    }
  end

  def switch_state_on_create
    @office_id = if mutation_type == 'head_to_unit'
                   receiving_office_id
                 else
                   sender_office_id
                 end
    @msg_body = if mutation_type == 'head_to_unit'
                  'Moker Sudah Dikirim dari Kantor Pusat, Silahkan konfirmasi penerimaan'
                else
                  "Moker Perlu Konfirmasi Pengiriman untuk Unit #{receiving_office_name}"
                end
  end

  def switch_state_on_approve
    @office_id = receiving_office_id
    @msg_body = "Moker Sudah Dikirim dari Unit #{sender_office_name}, Silahkan konfirmasi penerimaan"
  end

  def send_notification_on_create
    switch_state_on_create
    res = Notifications::SendNotificationService.new(notification_hash)
    res.execute
  end

  def send_notification_on_approve
    switch_state_on_approve
    res = Notifications::SendNotificationService.new(notification_hash)
    res.execute
  end
end
