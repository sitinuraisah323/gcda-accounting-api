# Application Controller
class ApplicationController < ActionController::Base
  before_action :current_user
  before_action :set_notification
  skip_before_action :verify_authenticity_token
  include ActionController::MimeResponds
  include ActionController::Serialization
  include Response
  include Converter

  def auth
    @auth ||= Auth::AuthorizeService.new
  end

  def current_user
    params.key?(:token) ? auth.set_token("Bearer #{params[:token]}") : auth.set_token(request.headers['Authorization'])
    @current_user ||= auth.current_user

    response_auth_failed if @current_user.nil?
    @current_user
  end

  def get_master(url)
    auth.get_master(url)
  end

  def send_notification(notification_hash)
    res = Notifications::SendNotificationService.new(notification_hash)
    res.execute
  end

  def set_notification
    request.env['exception_notifier.exception_data'] = { 'server' => request.env['SERVER_NAME'] }
  end

  def set_current_user
    return render json: { message: 'Unauthorize' }, status: :unauthorized unless params[:token].present?

    auth.set_token("Bearer #{params[:token]}")
    @current_user = auth.current_user
  end

  def office_code_getter(office_id: current_user.office_id)
    @office = Helpers::CodeSetterService.new(office_id)
  end

  def check_cashier_status
    cashier = DailyCash.where(office_id: current_user.office_id, date_open: Date.today, status: true)

    response_bad('Kasir Tutup') unless cashier.present?
  end

  def is_unit
    response_bad 'Aksi Hanya Untuk Kantor Unit' unless current_user.office_type == 'unit'
  end

  def office_hash
    @office_hash = { created_by_id: current_user.id,
                     office_id: current_user.office_id,
                     office_name: current_user.office_name,
                     branch_id: current_user.branch,
                     area_id: current_user.area,
                     region_id: current_user.region }
  end

  def notify_slack(e)
    SlackNotifier::CLIENT.ping "#{e.message} : (#{e.class}) : #{e.backtrace}"
  end
end
