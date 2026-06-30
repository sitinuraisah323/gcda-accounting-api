module Api
  module V1
    # COA Controller
    class DashboardsController < ApplicationController
      before_action :assign_transaction_params, :assign_cashbook, only: :show
      def show
        render json: accounting_hash.merge(transaction_hash)
      end

      private

      def assign_cashbook
        account_number = if current_user.office_type == 'unit'
                           "1110#{current_user.office_code}"
                         else
                           '1110000'
                         end
        cash_account = Account.find_by(number: account_number)
        @ledgers = if cash_account.present?
                     cash_account.journal_entries.where(office_id: current_user.office_id)
                                 .page(params[:page] || 1).per(params[:per_page] || 10)
                                 .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
                   else
                     []
                   end
        @ledgers = @ledgers.map { |ledgers| LedgerItemSerializer.new(ledgers, root: false) }
      end

      def transaction_filter(month, type)
        data = []
        month = to_boolean(month)
        begin_date = params.key?(:begin_date) ? params[:begin_date].to_date.beginning_of_month : Date.today.beginning_of_month
        end_date = params.key?(:end_date) ? params[:end_date].to_date.end_of_month : Date.today.end_of_month

        transactions = month ? Dashboard.where('EXTRACT(YEAR FROM date) = ? ', begin_date.year) : Dashboard.where(date: begin_date..end_date)
        transactions = transactions.where(office_id: current_user.office_id)
        record = transactions.as_json

        (month ? 12 : end_date.day).times do |i|
          if month
            row = record.select { |r| r['date'].to_date.month == (i + 1) }
          else
            date = begin_date + i
            row = record.select { |r| r['date'].to_date == date }
          end

          data.push({
                      date: month ? (Date::MONTHNAMES[i + 1]) : (begin_date + i),
                      value: row.present? ? row[0]["os_#{type}"] : nil
                    })
        end

        data
      end

      def accounting_hash
        data = {
          office_name: current_user.office_name,
          cash: {
            today_initial_balance: DailyCash.where(office_id: current_user.office_id).last.try(:opening_balance) || 0,
            remaining_balance: DailyCash.where(office_id: current_user.office_id).last.try(:remaining_balance) || 0
          },
          petty_cash: {
            today_initial_balance: PettyCash.where(office_id: current_user.office_id).last.try(:opening_balance) || 0,
            remaining_balance: PettyCash.where(office_id: current_user.office_id).last.try(:remaining_balance) || 0
          },
          cash_flow: @ledgers,
          income: transaction_filter(params[:income_is_monthly], :income)
        }
        data = data.except(:cash, :petty_cash, :cash_flow) if current_user.office_type == 'head'

        data
      end

      def transaction_hash
        assign_transaction_dashboard
      end

      def assign_transaction_params
        office_type = "&office_type=#{current_user.office_type}"
        office_id = "office_id=#{current_user.office_type == 'head' ? '' : current_user.office_id}"
        begin_date = params.key?(:begin_date) ? "&begin_date=#{params[:begin_date]}" : ''
        end_date = params.key?(:end_date) ? "&end_date=#{params[:end_date]}" : ''
        disbursement_is_monthly = "&disbursement_is_monthly=#{params[:disbursement_is_monthly]}"
        repayment_is_monthly = "&repayment_is_monthly=#{params[:repayment_is_monthly]}"
        prolongation_is_monthly = "&prolongation_is_monthly=#{params[:prolongation_is_monthly]}"
        installment_is_monthly = "&installment_is_monthly=#{params[:installment_is_monthly]}"
        income_is_monthly = "&income_is_monthly=#{params[:income_is_monthly]}"
        dpd_is_monthly = "&dpd_is_monthly=#{params[:dpd_is_monthly]}"
        @transaction_params = office_id + begin_date + end_date + disbursement_is_monthly + repayment_is_monthly +
                              prolongation_is_monthly + installment_is_monthly + income_is_monthly + dpd_is_monthly + office_type
      end

      def assign_transaction_dashboard
        response = RestClient.get "#{ENV['API_URL_TRANSACTION']}/api/v1/dashboards?#{@transaction_params}"
      rescue RestClient::Unauthorized, RestClient::Forbidden, RestClient::ImATeapot, RestClient::NotFound
        nil
      else
        JSON.parse(response.body)
      end
    end
  end
end
