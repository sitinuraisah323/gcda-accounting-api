module Api
  module V1
    # COA Controller
    class BranchOfficeAccountsController < ApplicationController
      before_action :set_branch_office_account, only: [:show, :update, :destroy]

      def index
        @branch_office_accounts = BranchOfficeAccount.page(params[:page] || 1).per(params[:per_page] || 10)
                                                     .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @branch_office_accounts = if params[:search]
                                    @branch_office_accounts.search(params[:search])
                                  else
                                    @branch_office_accounts
                                  end
        serial_branch_office_accounts = @branch_office_accounts.map { |branch_office_accounts| BranchOfficeAccountSerializer.new(branch_office_accounts, root: false) }
        response_index(@branch_office_accounts, serial_branch_office_accounts)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      def autocomplete
        @branch_office_account = BranchOfficeAccount.where(branch_office_id: current_user.office_id)
                                                    .search(params[:query])
                                                    .order(branch_office_name: :asc)
                                                    .limit(10)
        response_success(@branch_office_account, 'Data Ditemukan')
      end

      # GET /branch_office_account/1
      def show
        @branch_office_account = BranchOfficeAccountSerializer.new(@branch_office_account)
        response_success(@branch_office_account, 'Data Ditemukan')
      end

      # POST /branch_office_account
      def create
        @branch_office_account = BranchOfficeAccount.new(branch_office_account_params.merge(created_by_id: current_user.id))
        @branch_office_account_serial = BranchOfficeAccountSerializer.new(@branch_office_account)

        if @branch_office_account.save
          response_created(@branch_office_account_serial, 'Data Rekening Kantor Tersimpan')
        else
          response_error(@branch_office_account, 'Data Rekening Kantor Gagal Tersimpan')
        end
      end

      # PATCH/PUT /branch_office_account/1
      def update
        if @branch_office_account.update(branch_office_account_params.merge(updated_by_id: current_user.id))
          response_updated(@branch_office_account, 'Data Rekening Kantor Terupdate')
        else
          response_error(@branch_office_account, 'Data Rekening Kantor Gagal Terupdate')
        end
      end

      # DELETE /branch_office_account/1
      def destroy
        return unless @branch_office_account.destroy

        response_ok('Data branch_office_account Terhapus')
        @branch_office_account.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_branch_office_account
        @branch_office_account = BranchOfficeAccount.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def branch_office_account_params
        params.require(:branch_office_account).permit(:bank_name, :bank_code, :account_name, :account_number,
                                                      :branch_office_id, :branch_office_name)
      end
    end
  end
end
