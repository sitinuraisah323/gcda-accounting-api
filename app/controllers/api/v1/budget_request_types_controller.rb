# BudgetRequestType Controller
module Api
  module V1
    # BudgetRequestType Controller
    class BudgetRequestTypesController < ApplicationController
      before_action :set_budget_request_type, only: [:show, :update, :destroy]

      # GET /budget_request_type
      def index
        @budget_request_types = BudgetRequestType.page(params[:page] || 1).per(params[:per_page] || 10)
                                                 .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @budget_request_types = if params[:search]
                                  @budget_request_types.search(params[:search])
                                else
                                  @budget_request_types
                                end
        serial_budget_request_types = @budget_request_types.map { |budget_request_types| BudgetRequestTypeSerializer.new(budget_request_types, root: false) }
        response_index(@budget_request_types, serial_budget_request_types)
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @budget_request_type = BudgetRequestType.where('name ILIKE ?', "%#{params[:query]}%")
                                                .order(name: :asc)
                                                .limit(10)
        response_success(@budget_request_type, 'Data Ditemukan')
      end

      # GET /budget_request_type/1
      def show
        @budget_request_type = BudgetRequestTypeSerializer.new(@budget_request_type)
        response_success(@budget_request_type, 'Data Ditemukan')
      end

      # POST /budget_request_type
      def create
        @budget_request_type = BudgetRequestType.new(budget_request_type_params.merge(created_by_id: current_user.id))
        @budget_request_type_serial = BudgetRequestTypeSerializer.new(@budget_request_type)

        if @budget_request_type.save
          response_created(@budget_request_type_serial, 'Data Jenis Pengajuan Tersimpan')
        else
          response_error(@budget_request_type, 'Data Jenis Pengajuan Gagal Tersimpan')
        end
      end

      # PATCH/PUT /budget_request_type/1
      def update
        if @budget_request_type.update(budget_request_type_params.merge(updated_by_id: current_user.id))
          response_updated(@budget_request_type, 'Data Jenis Pengajuan Terupdate')
        else
          response_error(@budget_request_type, 'Data Jenis Pengajuan Gagal Terupdate')
        end
      end

      # DELETE /budget_request_type/1
      def destroy
        return unless @budget_request_type.destroy

        response_ok('Data budget_request_type Terhapus')
        @budget_request_type.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_budget_request_type
        @budget_request_type = BudgetRequestType.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def budget_request_type_params
        params.require(:budget_request_type).permit(:name, :coa_id, :description, :status)
      end
    end
  end
end
