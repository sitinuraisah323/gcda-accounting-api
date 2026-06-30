# cAccount Controller
module Api
  module V1
    # Account Controller
    class AccountsController < ApplicationController
      before_action :set_account, only: [:show, :destroy]
      skip_before_action :current_user, only: :autocomplete

      # GET /account
      def index
        @accounts = Account.page(params[:page] || 1).per(params[:per_page] || 10)
                           .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @accounts = if params[:search]
                      @accounts.search(params[:search])
                    else
                      @accounts
                    end
        serial_accounts = @accounts.map { |accounts| AccountSerializer.new(accounts, root: false) }
        response_index(@accounts, serial_accounts)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      def autocomplete
        @accounts = Account.where(code: get_region_code)
                           .where.not(
                             account_number: Account
                               .where("CAST(account_number AS TEXT) ILIKE '1110%' and CAST(account_number AS TEXT) not ILIKE ?", "1110#{get_office_code}")
                               .pluck(:account_number)
                           ).where('item ILIKE ?', "%#{params[:query]}%")
                           .order(account_number: :asc)
                           .limit(10)
        response_success(@accounts, 'Data Ditemukan')
      end

      def create_array
        params[:accounts].each do |obj|
          number = obj[:number].to_s
          category_id = Category.find_by(number: number[0..1]).try(:id)
          return if category_id.nil?

          acc = Account.new(name: obj[:name],
                            number: number,
                            code: obj[:code],
                            regional_id: obj[:regional_id],
                            category_id: category_id)
          acc.save
        end
        response_ok('ok')
      end

      # GET /account/1
      def show
        response_success(@account, 'Data Ditemukan')
      end

      # POST /account
      def create
        @account = Account.new(account_params.merge(created_by_id: current_user.id))
        @account_serial = AccountSerializer.new(@account)

        if @account.save
          response_created(@account_serial, 'Data Akun Tersimpan')
        else
          response_error(@account, 'Data Akun Gagal Tersimpan')
        end
      end

      # DELETE /account/1
      def destroy
        return unless @account.destroy

        response_ok('Data account Terhapus')
        @account.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def get_office_code
        default_office_code = '000'
        return default_office_code if params[:office_id].blank?

        office_code_getter(office_id: params[:office_id]).try(:call_office_code)
      end

      def get_region_code
        return params[:region_code] if params.key?(:region_code)

        default_region_code = '00'
        return default_region_code if params[:office_id].blank?

        office_code_getter(office_id: params[:office_id]).try(:call_region_code)
      end

      def set_account
        @account = Account.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def account_params
        params.require(:account).permit(:description, :document_number, :non_transactional_id,
                                        :amount)
      end
    end
  end
end
