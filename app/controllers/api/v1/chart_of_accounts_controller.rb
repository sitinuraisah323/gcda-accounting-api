# cChartOfAccount Controller
module Api
  module V1
    # ChartOfAccount Controller
    class ChartOfAccountsController < ApplicationController
      before_action :set_chart_of_account, only: [:show, :destroy, :update]
      skip_before_action :current_user, only: :autocomplete

      # GET /chart_of_account
      def index
        @chart_of_accounts = Category.where(is_parent: true).order(number: :asc)
        @chart_of_accounts = @chart_of_accounts.search(params[:search]) if params[:search]

        serial_chart_of_accounts = @chart_of_accounts.map do |chart_of_account|
          chart_of_account.regional_id = params[:regional_id] if params.key?(:regional_id)
          ChartOfAccountSerializer.new(chart_of_account, root: false)
        end
        response_success(serial_chart_of_accounts, 'Index Data COA')
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @chart_of_accounts = Account.where('name ILIKE ?', "%#{params[:query]}%")
                                    .order(number: :asc)
                                    .limit(10)
        @chart_of_accounts = @chart_of_accounts.map { |coa| AccountSerializer.new(coa, root: false) }
        response_success(@chart_of_accounts, 'Data Ditemukan')
      end

      # GET /chart_of_account/1
      def show
        response_success(@chart_of_account, 'Data Ditemukan')
      end

      # POST /chart_of_account
      def create
        @chart_of_account = Category.new(category_params.merge(created_by_id: current_user.id))
        @chart_of_account_serial = ChartOfAccountSerializer.new(@chart_of_account)

        if @chart_of_account.save
          response_created(@chart_of_account_serial, 'Data Akun Tersimpan')
        else
          response_error(@chart_of_account, 'Data Akun Gagal Tersimpan')
        end
      end

      def update
        if @chart_of_account.update(category_params.merge(updated_by_id: current_user.id))
          response_updated(@chart_of_account, 'Data COA Terupdate')
        else
          response_error(@chart_of_account, 'Data COA Gagal Terupdate')
        end
      rescue StandardError
        response_bad('Ada kesalahan pada Sistem, silahkan hubungi admin')
      end

      # DELETE /chart_of_account/1
      def destroy
        return response_bad('Data COA Gagal Terhapus') unless @chart_of_account.destroy

        response_ok('Data COA Terhapus')
        @chart_of_account.update(deleted_by_id: current_user.id)
      rescue StandardError
        response_bad('COA sudah terpakai tidak bisa dihapus')
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_chart_of_account
        @chart_of_account = Category.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def category_params
        params.require(:category).permit(:name, :parent_id, :is_parent, :number,
                                         accounts_attributes: [:id, :name, :number, :code, :regional_id, :_destroy],
                                         categories_attributes: [:id, :name, :number, :_destroy])
      end
    end
  end
end
