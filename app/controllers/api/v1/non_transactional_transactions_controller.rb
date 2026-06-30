# NonTransactionalTransaction Controller
module Api
  module V1
    # NonTransactionalTransaction Controller
    class NonTransactionalTransactionsController < ApplicationController
      before_action :set_non_transactional_transaction, only: [:show, :update, :destroy, :approve, :reject, :non_transactional_download_attachment]
      before_action :check_cashier_status, only: [:create, :update, :destroy, :approve, :reject]
      before_action :is_unit, only: [:create, :update, :delete, :approve, :reject]
      before_action :draft?, only: [:approve, :reject]
      before_action :set_non_transactional_transactions, only: :index

      # GET /non_transactional_transaction
      def index
        index_setter_service = Helpers::IndexSetterService.new(records: @non_transactional_transactions, params: params, serializer: NonTransactionalTransactionSerializer)
        response_index(index_setter_service.paginated_records, index_setter_service.serialized_records)
      rescue StandardError => e
        notify_slack(e)
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      # GET /non_transactional_transaction/1
      def show
        @detail_non_transactional_transaction = DetailNonTransactionalSerializer.new(@non_transactional_transaction, root: false)
        response_success(@detail_non_transactional_transaction, 'Data Ditemukan')
      end

      # POST /non_transactional_transaction
      def create
        @amount = non_transactional_transaction_params[:amount].to_i
        return response_bad(check_balance) if check_balance == 'Saldo Kasir Tidak Cukup'

        @non_transactional_transaction = NonTransactionalTransaction.new(non_transactional_transaction_params.merge(office_hash.merge(cash_type: @cash_type)))
        @non_transactional_transaction_serial = NonTransactionalTransactionSerializer.new(@non_transactional_transaction)

        if @non_transactional_transaction.save
          response_created(@non_transactional_transaction_serial, 'Data Akun Tersimpan')
        else
          response_error(@non_transactional_transaction, 'Data Akun Gagal Tersimpan')
        end
      end

      def update
        if @non_transactional_transaction.update(non_transactional_transaction_params.merge(updated_by_id: current_user.id))
          response_updated(@non_transactional_transaction, 'Data Non Transaksional Terupdate')
        else
          response_error(@non_transactional_transaction, 'Data Non Transaksional Gagal Terupdate')
        end
      end

      def approve
        @amount = @non_transactional_transaction.amount
        return response_bad(check_balance) if check_balance == 'Saldo Kasir Tidak Cukup'

        non_transactional_service = NonTransactionals::NonTransactionalTransactionService.new(expense: @non_transactional_transaction,
                                                                                              current_user: current_user)
        non_transactional_service.publish_journals

        if @non_transactional_transaction.update(status: :published, publish_time: DateTime.now)
          response_updated(@non_transactional_transaction, 'Data Non Transaksional Disetujui')
        else
          response_error(@non_transactional_transaction, 'Data Non Transaksional Gagal Terupdate')
        end
      end

      def reject
        if @non_transactional_transaction.update(status: :rejected)
          response_updated(@non_transactional_transaction, 'Data Non Transaksional Ditolak')
        else
          response_error(@non_transactional_transaction, 'Data Non Transaksional Gagal Terupdate')
        end
      end

      # DELETE /non_transactional_transaction/1
      def destroy
        return unless @non_transactional_transaction.destroy

        response_ok('Data non_transactional_transaction Terhapus')
        @non_transactional_transaction.update(deleted_by_id: current_user.id)
      end

      def non_transactional_download_attachment
        file_name = @non_transactional_transaction.attachment.url.to_s
        file_download = open(file_name)
        file_type_head = params[:type] == 'pdf' ? 'application/pdf' : 'image/jpeg'
        type = params[:type] == 'pdf' ? 'pdf' : 'jpeg'
        send_file(
          file_download,
          filename: "Non Transactional #{@non_transactional_transaction.id}.#{type}",
          type: file_type_head,
          disposition: params.key?(:force_download) ? 'attachment' : 'inline'
        )
      end

      def check_balance
        office_id = current_user.office_id
        @cash_type = NonTransactional.find(non_transactional_transaction_params[:non_transactional_id]).try(:cash_type)

        balance = if @cash_type == 'petty_cash'
                    PettyCash.where(office_id: office_id).last.try(:remaining_balance)
                  else
                    DailyCash.where(office_id: office_id).last.try(:remaining_balance)
                  end
        response = if check_remaining_balance_non_transactional(balance).negative? # ditambah cek type penerimaan jgn di validasi
                     'Saldo Kasir Tidak Cukup'
                   else
                     ''
                   end
      end

      def check_remaining_balance_non_transactional(remaining_balance)
        remaining_balance - @amount
      end

      def export_non_transactional
        respond_to do |format|
          format.xlsx do
            auth.set_token("Bearer #{params[:token]}")
            non_transactional_service = NonTransactionals::NonTransactionalTransactionService.new(expenses: NonTransactionalTransaction,
                                                                                                  current_user: auth.current_user)
            @non_transactional_transactions = non_transactional_service.set_non_transactional_transactions
            @index_setter_service = Helpers::IndexSetterService.new(records: @non_transactional_transactions, params: params, serializer: NonTransactionalTransactionSerializer)
            render xlsx: "Non-Transactional #{Date.today}", template: 'xlsx/non_transactional.xlsx.axlsx'
          end
        end
      end

      private

      def draft?
        response_bad('Transaksi Pernah Sudah Disetujui/Ditolak') unless @non_transactional_transaction.status == 'draft'
      end

      # Use callbacks to share common setup or constraints between actions.

      def set_non_transactional_transaction
        @non_transactional_transaction = NonTransactionalTransaction.find(params[:id])
      rescue StandardError => e
        notify_slack(e)
        response_not_found('Data Tidak Ditemukan')
      end

      def set_non_transactional_transactions
        non_transactional_service = NonTransactionals::NonTransactionalTransactionService.new(expenses: NonTransactionalTransaction,
                                                                                              current_user: current_user)
        @non_transactional_transactions = non_transactional_service.set_non_transactional_transactions
      rescue StandardError => e
        notify_slack(e)
        response_not_found('Ada Kesalahan silahkan Hubungi Admin')
      end

      # Only allow a trusted parameter "white list" through.
      def non_transactional_transaction_params
        params.require(:non_transactional_transaction).permit(:description, :document_number, :number, :amount,
                                                              :non_transactional_id, :attachment)
      end
    end
  end
end
