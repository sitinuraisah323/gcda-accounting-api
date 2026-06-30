# cAccountTransaction Controller
module Api
  module V1
    # AccountTransaction Controller
    class BranchAccountTransactionsController < ApplicationController
      before_action :set_account_transaction, only: [:show, :update, :destroy]

      # GET /account_transaction
      def index
        @account_transactions = BranchAccountTransaction.page(params[:page] || 1).per(params[:per_page] || 10)
                                                        .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @account_transactions = if params[:search]
                                  @account_transactions.search(params[:search])
                                else
                                  @account_transactions
                                end
        serial_account_transactions = @account_transactions.map { |account_transactions| BranchAccountTransactionSerializer.new(account_transactions, root: false) }
        response_index(@account_transactions, serial_account_transactions)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      def autocomplete
        @account_transaction = BranchAccountTransaction.search(params[:query])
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
        @account_transaction = BranchAccountTransaction.new(account_transaction_params.merge(created_by_id: current_user.id,
                                                                                             branch_sender_id: current_user.office_id,
                                                                                             branch_sender_name: current_user.office_name))
        @account_transaction_serial = BranchAccountTransactionSerializer.new(@account_transaction)

        if @account_transaction.save
          response_created(@account_transaction_serial, 'Data Transaksi rekening Cabang Tersimpan')
        else
          response_error(@account_transaction, 'Data Transaksi rekening Cabang Gagal Tersimpan')
        end
      end

      # PATCH/PUT /account_transaction/1
      def update
        if @account_transaction.update(account_transaction_params.merge(updated_by_id: current_user.id,
                                                                        branch_sender_id: current_user.office_id,
                                                                        branch_sender_name: current_user.office_name))
          response_updated(@account_transaction, 'Data Transaksi rekening Cabang Terupdate')
        else
          response_error(@account_transaction, 'Data Transaksi rekening Cabang Gagal Terupdate')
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
        @account_transaction = BranchAccountTransaction.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def account_transaction_params
        params.require(:branch_account_transaction).permit(:branch_account_sender_id, :branch_account_receiver_id,
                                                           :transaction_type, :branch_receiver_id, :branch_receiver_name,
                                                           :amount, :description, :interest_rate, :office_cash,
                                                           :petty_cash, :unforeseen_expenses)
      end
    end
  end
end
