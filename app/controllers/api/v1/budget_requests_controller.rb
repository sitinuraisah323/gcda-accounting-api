# cBudgetRequest Controller
module Api
  module V1
    # BudgetRequest Controller
    class BudgetRequestsController < ApplicationController
      before_action :set_budget_request, only: [:show, :update, :destroy, :reject_request, :cancel_request]
      before_action :check_office, only: :index

      # GET /budget_request
      def index
        @budget_requests = @budget_requests.page(params[:page] || 1).per(params[:per_page] || 10)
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

      def autocomplete
        @budget_request = BudgetRequest.search(params[:query])
                                       .order(item: :asc)
                                       .limit(10)
        response_success(@budget_request, 'Data Ditemukan')
      end

      # GET /budget_request/1
      def show
        @budget_request = BudgetRequestSerializer.new(@budget_request, root: false)
        response_success(@budget_request, 'Data Ditemukan')
      end

      # POST /budget_request
      def create
        @budget_request = BudgetRequest.new(budget_request_params.merge(created_by_id: current_user.id,
                                                                        requested_user_name: "#{current_user.first_name} #{current_user.last_name}",
                                                                        requested_user_id: current_user.id,
                                                                        branch_office_id: current_user.office_id,
                                                                        branch_office_name: current_user.office_name,
                                                                        request_date: DateTime.now,
                                                                        code: generate_number))
        @budget_request_serial = BudgetRequestSerializer.new(@budget_request)

        if @budget_request.save
          response_created(@budget_request_serial, 'Data Permintaan Tersimpan')
        else
          response_error(@budget_request, 'Data Permintaan Gagal Tersimpan')
        end
      end

      # PATCH/PUT /budget_request/1
      def update
        if @budget_request.status == 'in_progress'
          if @budget_request.update(budget_request_params.merge(updated_by_id: current_user.id,
                                                                requested_user_name: "#{current_user.first_name} #{current_user.last_name}",
                                                                requested_user_id: current_user.id,
                                                                branch_office_id: current_user.office_id,
                                                                branch_office_name: current_user.office_name))
            response_updated(@budget_request, 'Data Permintaan Terupdate')
          else
            response_error(@budget_request, 'Data Permintaan Gagal Terupdate')
          end
        else
          response_bad('Request tidak bisa dibatalkan')
        end
      end

      # DELETE /budget_request/1
      def destroy
        return unless @budget_request.destroy

        response_ok('Data budget_request Terhapus')
        @budget_request.update(deleted_by_id: current_user.id)
      end

      def reject_request
        @budget_request.update(budget_request_params.merge(rejected_by_id: current_user.id,
                                                           rejected_by_name: "#{current_user.first_name} #{current_user.last_name}",
                                                           status: :rejected))
        @budget_request = BudgetRequestSerializer.new(@budget_request, root: false)
        response_success(@budget_request, 'Data berhasil ditolak')
      end

      def cancel_request
        if @budget_request.status == 'in_progress'
          @budget_request.update(status: :cancelled)
          @budget_request = BudgetRequestSerializer.new(@budget_request, root: false)
          response_success(@budget_request, 'data permintaan berhasil dibatalkan')
        else
          response_bad('Request tidak bisa dibatalkan')
        end
      end

      private

      def check_office
        @budget_requests = if current_user.office_type == 'head'
                             BudgetRequest
                           else
                             BudgetRequest.where(branch_office_id: current_user.office_id)
                           end
      end

      # Use callbacks to share common setup or constraints between actions.
      def set_budget_request
        @budget_request = BudgetRequest.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      def generate_number
        get_master('number_formats/generate?type=finance')['data']
      rescue StandardError
        ''
      end

      def send_notification(data)
        ActionCable.server.broadcast 'requesting_notification',
                                     message: 'Ada Budget Perlu Aproval',
                                     link: "#{ENV['BASE_URL']}/api/v1/budget_requests/" + data.id.to_s
      end

      # Only allow a trusted parameter "white list" through.
      def budget_request_params
        params.require(:budget_request).permit(:nominal, :description, :attachment, :budget_request_type_id, :status,
                                               :rejection_reason, :rejected_by_id, :rejected_by_name)
      end
    end
  end
end
