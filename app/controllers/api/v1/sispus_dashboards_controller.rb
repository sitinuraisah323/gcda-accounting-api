module Api
  module V1
    class SispusDashboardsController < ApplicationController
      before_action :assign_summary_params, only: [:assign_summary_transaction]
      before_action :check_user_login, only: [:index]
      before_action :current_user, only: [:index, :export_dashboards]
      before_action :check_user_export, only: [:export_dashboards]
      before_action :get_all_unit, only: [:index]
      before_action :get_data_excel, only: [:export_dashboards]

      def index
        respond_to do |format|
          format.json do
            response_dashboard(@units, @transaction_unit)
          end
        end
      end

      def export_dashboards
        respond_to do |format|
          format.xlsx do
            render xlsx: 'export_dashboards', template: 'xlsx/sispus_dashboards.xlsx.axlsx'
          end
        end
      end

      private

      def check_user_login
        return render json: { message: 'Unauthorize' }, status: :unauthorized if request.headers['Authorization'].nil?
      end

      def check_user_export
        render json: { message: 'Unauthorize' }, status: :unauthorized unless params[:token].present?
      end

      def get_data_excel
        params[:q] ||= {}
        page = params.key?(:page) ? "page=#{params[:page]}" : 'page=1'
        per_page = params.key?(:per_page) ? "&per_page=#{params[:per_page]}" : '&per_page=100'
        @params_excel = page + per_page
        if params[:q].key?(:office_id_eq)
          office_id = "&q[id_eq]=#{params[:q][:office_id_eq]}"
          @params_excel += office_id
          @units = get_master("unit_offices?#{@params_excel}")
        else
          @units = get_master("unit_offices?#{@params_excel}")
        end

        @date = if params[:q].key?(:date)
                  params[:q][:date]
                else
                  Date.yesterday
                end

        @transaction_unit_export = loop_office_type_transaction(@units['data'])
      end

      def get_all_unit
        params[:q] ||= {}

        page = params.key?(:page) ? "page=#{params[:page]}" : 'page=1'
        per_page = params.key?(:per_page) ? "&per_page=#{params[:per_page]}" : '&per_page=10'
        search = params.key?(:search) ? "&search=#{params[:search]}" : ''
        branch_office_id_eq = params[:q].key?(:branch_id_eq) ? "&q[branch_office_id_eq]=#{params[:q][:branch_id_eq]}" : ''
        office_id = params[:q].key?(:office_id_eq) ? "&q[id_eq]=#{params[:q][:office_id_eq]}" : ''

        @unit_params = page + per_page + search + branch_office_id_eq + office_id
        @units = get_master("/unit_offices?#{@unit_params}")
        @transaction_unit = loop_office_type_transaction(@units['data'])
      end

      def loop_office_type_transaction(units)
        units.map do |unit|
          SispusDashboardsSerializer.new(
            {
              unit: unit,
              cash_book: assign_cashbook(unit['code'], unit['id']),
              total_cashbook_credit: @total_credit,
              total_cashbook_debit: @total_debit,
              accounting: assign_accounting_dashboard(unit),
              summary_transaction: assign_summary_transaction(unit['id'])
            }, root: false
          )
        end
      end

      def assign_summary_params(office_id)
        page = params.key?(:page) ? "page=#{params[:page]}" : 'page=1'
        per_page = params.key?(:per_page) ? "&per_page=#{params[:per_page]}" : '&per_page=10'
        date = params[:q].key?(:date) ? "&q[date_eq]=#{params[:q][:date]}" : "&q[date_eq]=#{Date.yesterday.beginning_of_day.strftime('%Y-%m-%d')}"
        if params[:q].key?(:office_id_eq)
          office_id_params = "q[office_id_eq]=#{params[:q][:office_id_eq]}"
          @summary_params = office_id_params + date
        else
          office_id_params = "q[office_id_eq]=#{office_id}"
          @summary_params = office_id_params + date
        end
      end

      def assign_summary_transaction(office_id)
        response = RestClient.get("#{ENV['API_URL_TRANSACTION']}/api/v1/summary_transaction?#{assign_summary_params(office_id)}")
      rescue RestClient::Unauthorized, RestClient::Forbidden, RestClient::ImATeapot, RestClient::NotFound
        nil
      else
        JSON.parse(response.body)
      end

      def assign_accounting_dashboard(unit)
        begin_date = params[:q].key?(:date) ? params[:q][:date].to_date.beginning_of_day : Date.yesterday.beginning_of_day
        end_date = params[:q].key?(:date) ? params[:q][:date].to_date.end_of_day : Date.yesterday.end_of_day

        today_initial_balance = DailyCash.where(office_id: unit['id'], created_at: begin_date..end_date).last.try(:opening_balance) || 0
        remaining_balance = DailyCash.where(office_id: unit['id'], created_at: begin_date..end_date).last.try(:remaining_balance) || 0
        closing_balance = DailyCash.where(office_id: unit['id'], created_at: begin_date..end_date).last.try(:closing_report).try(:closing_balance) || 0

        data = {
          cash: {
            today_initial_balance: today_initial_balance,
            remaining_balance: remaining_balance,
            closing_balance: closing_balance
          }
        }

        data
      end

      def assign_cashbook(unit_code, unit_id)
        account_number = "1110#{unit_code}"
        cash_account = Account.find_by(number: account_number)
        begin_date = params[:q].key?(:date) ? params[:q][:date].to_date.beginning_of_day : Date.yesterday.beginning_of_day
        end_date = params[:q].key?(:date) ? params[:q][:date].to_date.end_of_day : Date.yesterday.end_of_day

        @ledgers = if cash_account.present?
                     cash_account.journal_entries.where.not(daily_cash_id: nil).where(office_id: unit_id, created_at: begin_date..end_date)
                   else
                     []
        end

        if @ledgers.present?
          @total_credit = @ledgers.credit.sum(&:amount)
          @total_debit = @ledgers.debit.sum(&:amount)
        else
          @total_debit = 0
          @total_credit = 0
        end
      end
    end
  end
end
