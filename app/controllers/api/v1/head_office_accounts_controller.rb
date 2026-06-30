module Api
  module V1
    # COA Controller
    class HeadOfficeAccountsController < ApplicationController
      before_action :set_head_office_account, only: [:show, :update, :destroy]

      def index
        @head_office_accounts = HeadOfficeAccount.page(params[:page] || 1).per(params[:per_page] || 10)
                                                 .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @head_office_accounts = if params[:search]
                                  @head_office_accounts.search(params[:search])
                                else
                                  @head_office_accounts
                                end
        serial_head_office_accounts = @head_office_accounts.map { |head_office_accounts| HeadOfficeAccountSerializer.new(head_office_accounts, root: false) }
        response_index(@head_office_accounts, serial_head_office_accounts)
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @head_office_account = HeadOfficeAccount.where(head_office_id: current_user.office_id)
                                                .search(params[:query])
                                                .order(head_office_name: :asc)
                                                .limit(10)
        response_success(@head_office_account, 'Data Ditemukan')
      end

      # GET /head_office_account/1
      def show
        @head_office_account = HeadOfficeAccountSerializer.new(@head_office_account)
        response_success(@head_office_account, 'Data Ditemukan')
      end

      # POST /head_office_account
      def create
        @head_office_account = HeadOfficeAccount.new(head_office_account_params.merge(created_by_id: current_user.id))
        @head_office_account_serial = HeadOfficeAccountSerializer.new(@head_office_account)

        if @head_office_account.save
          response_created(@head_office_account_serial, 'Data Rekening Kantor Pusat Tersimpan')
        else
          response_error(@head_office_account, 'Data Rekening Kantor Pusat Gagal Tersimpan')
        end
      end

      # PATCH/PUT /head_office_account/1
      def update
        if @head_office_account.update(head_office_account_params.merge(updated_by_id: current_user.id))
          response_updated(@head_office_account, 'Data Rekening Kantor Pusat Terupdate')
        else
          response_error(@head_office_account, 'Data Rekening Kantor Pusat Gagal Terupdate')
        end
      end

      # DELETE /head_office_account/1
      def destroy
        return unless @head_office_account.destroy

        response_ok('Data head_office_account Terhapus')
        @head_office_account.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_head_office_account
        @head_office_account = HeadOfficeAccount.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def head_office_account_params
        params.require(:head_office_account).permit(:bank_name, :bank_code, :account_name, :account_number,
                                                    :head_office_id, :head_office_name)
      end
    end
  end
end
