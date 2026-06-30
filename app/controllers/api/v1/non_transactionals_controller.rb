# NonTransactional Controller
module Api
  module V1
    # NonTransactional Controller
    class NonTransactionalsController < ApplicationController
      before_action :set_non_transactional, only: [:show, :destroy, :update]
      skip_before_action :current_user, only: :autocomplete

      # GET /non_transactional
      def index
        @non_transactionals = NonTransactional.ransack(params[:q]).result
        @non_transactionals = @non_transactionals.page(params[:page] || 1).per(params[:per_page] || 10)
                                                 .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @non_transactionals = if params[:search]
                                @non_transactionals.search(params[:search])
                              else
                                @non_transactionals
                              end
        serial_non_transactionals = @non_transactionals.map { |non_transactional| NonTransactionalSerializer.new(non_transactional, root: false) }
        response_index(@non_transactionals, serial_non_transactionals)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      # AUTOCOMPLETE /non_transactional/1
      def autocomplete
        @non_transactionals = NonTransactional.joins(:non_transactional_items).where('non_transactional_items.region_id = ?', "#{params[:region_id]}").where('name ILIKE ?', "%#{params[:query]}%")
                                              .order(name: :asc)
                                              .limit(10)
        response_success(@non_transactionals, 'Data Ditemukan')
      end

      def get_non_transactionals
        @non_transactionals = NonTransactional.joins(:non_transactional_items).where('non_transactional_items.region_id = ?', "#{@current_user.region}").where('name ILIKE ?', "%#{params[:query]}%")
                                              .order(name: :asc)
                                              .limit(10)
        response_success(@non_transactionals, 'Data Ditemukan')
      end

      # GET /non_transactional/1
      def show
        response_success(NonTransactionalSerializer.new(@non_transactional, root: false), 'Data Ditemukan')
      end

      # POST /non_transactional
      def create
        @non_transactional = NonTransactional.new(non_transactional_params.merge(created_by_id: current_user.id))
        @non_transactional_serial = NonTransactionalSerializer.new(@non_transactional, root: false)

        if @non_transactional.save
          response_created(@non_transactional_serial, 'Data Akun Tersimpan')
        else
          response_error(@non_transactional, 'Data Akun Gagal Tersimpan')
        end
      end

      # PATCH/PUT /budget_request/1
      def update
        if @non_transactional.update(non_transactional_params.merge(updated_by_id: current_user.id))
          response_updated(@non_transactional, 'Data Non Transaksional Terupdate')
        else
          response_error(@non_transactional, 'Data Non Transaksional Gagal Terupdate')
        end
      end

      # DELETE /non_transactional/1
      def destroy
        return unless @non_transactional.destroy

        response_ok('Data non_transactional Terhapus')
        @non_transactional.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.

      def set_non_transactional
        @non_transactional = NonTransactional.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def non_transactional_params
        params.require(:non_transactional).permit(:name, :description, :transaction_type, :cash_type, :code,
                                                  non_transactional_items_attributes:
                                                  [:id, :region_id, :region_name, :account_id, :_destroy])
      end
    end
  end
end
