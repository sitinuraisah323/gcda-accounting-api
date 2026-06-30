# BudgetRequestType Controller
module Api
  module V1
    # BudgetRequestType Controller
    class BudgetRequestApprovalsController < ApplicationController
      before_action :set_budget_request, only: :update
      def index
        @budget_requests = BudgetRequest.where(status: :in_progress).page(params[:page] || 1).per(params[:per_page] || 10)
                                        .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @budget_requests = if params[:search]
                             @budget_requests.search(params[:search])
                           else
                             @budget_requests
                           end
        serial_budget_requests = @budget_requests.map { |budget_requests| BudgetRequestSerializer.new(budget_requests, root: false) }
        response_index(@budget_requests, serial_budget_requests)
      rescue StandardError => e
        response_bad(e)
      end

      def update
        if @budget_request.update(budget_request_approval_params.merge(
                                    updated_by_id: current_user.id,
                                    approved_by: "#{current_user.first_name} #{current_user.last_name}",
                                    approved_at: DateTime.now
                                  ))
          response_updated(@budget_request, 'Data Permintaan Budget Terupdate')
          send_notification
        else
          response_error(@budget_request, 'Data Permintaan Budget Gagal Terupdate')
        end
      end

      private

      def set_budget_request
        @budget_request = BudgetRequest.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      def send_notification
        ActionCable.server.broadcast 'approval_notification',
                                     message: 'Budget Sudah Di Approve',
                                     link: "#{ENV['BASE_URL']}/api/v1/budget_requests/" + params[:id]
      end

      def budget_request_approval_params
        params.require(:budget_request_approval).permit(:status)
      end
    end
  end
end
