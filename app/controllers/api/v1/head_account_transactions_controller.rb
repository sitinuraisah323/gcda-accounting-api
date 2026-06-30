# cAccountTransaction Controller
module Api
  module V1
    # AccountTransaction Controller
    class HeadAccountTransactionsController < ApplicationController
      before_action :set_account_transaction, only: [:show, :update, :destroy]

      # GET /account_transaction
      def index
        @account_transactions = AccountTransaction.page(params[:page] || 1).per(params[:per_page] || 10)
                                                  .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @account_transactions = if params[:search]
                                  @account_transactions.search(params[:search])
                                else
                                  @account_transactions
                                end
        serial_account_transactions = @account_transactions.map { |account_transactions| AccountTransactionSerializer.new(account_transactions, root: false) }
        response_index(@account_transactions, serial_account_transactions)
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @account_transaction = AccountTransaction.search(params[:query])
                                                 .order(item: :asc)
                                                 .limit(10)
        response_success(@account_transaction, 'Data Ditemukan')
      end

      # GET /account_transaction/1
      def show
        response_success(@account_transaction, 'Data Ditemukan')
      end

      # POST /account_transaction
      def create
        @account_transaction = AccountTransaction.new(account_transaction_params.merge(created_by_id: current_user.id,
                                                                                       head_office_id: current_user.office_id,
                                                                                       head_office_name: current_user.office_name))
        @account_transaction_serial = AccountTransactionSerializer.new(@account_transaction)

        if @account_transaction.save
          response_created(@account_transaction_serial, 'Data Transaksi Rekening Tersimpan')
        else
          response_error(@account_transaction, 'Data Transaksi Rekening Gagal Tersimpan')
        end
      end

      # PATCH/PUT /account_transaction/1
      def update
        if @account_transaction.update(account_transaction_params.merge(updated_by_id: current_user.id,
                                                                        head_office_id: current_user.office_id,
                                                                        head_office_name: current_user.office_name))
          response_updated(@account_transaction, 'Data Transaksi Rekening Terupdate')
        else
          response_error(@account_transaction, 'Data Transaksi Rekening Gagal Terupdate')
        end
      end

      # DELETE /account_transaction/1
      def destroy
        return unless @account_transaction.destroy

        response_ok('Data account_transaction Terhapus')
        @account_transaction.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_account_transaction
        @account_transaction = AccountTransaction.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def account_transaction_params
        params.require(:head_account_transaction).permit(:head_office_account_id, :branch_office_account_id,
                                                         :transaction_type, :branch_office_id, :branch_office_name,
                                                         :amount, :description,
                                                         :office_cash, :petty_cash, :unforeseen_expenses, :interest_rate)
      end
    end
  end
end
