# journals Controller
module Api
  module V1
    # journals  Controller
    class JournalsController < ApplicationController
      before_action :set_journal, only: [:show]
      before_action :validate_params, only: :create
      before_action :set_journals, only: :index
      skip_before_action :current_user, only: [:publish_journal, :autocomplete, :export]
      before_action :set_current_user, only: :export

      # GET /journals
      def index
        @journals = @journals.page(params[:page] || 1).per(params[:per_page] || 10)
                             .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @journals = @journals.where('name ILIKE ?', "%#{params[:search]}%") if params.key?(:search)
        serial_journals = @journals.map { |journals| JournalSerializer.new(journals, root: false) }
        response_index(@journals, serial_journals)
      rescue StandardError
        response_bad('Ada kesalahan pada Sistem, silahkan hubungi admin')
      end

      def export
        set_journals(@current_user)

        respond_to do |format|
          format.xlsx do
            render xlsx: 'journal_report',
                   template: 'xlsx/journal_report.xlsx.axlsx'
          end
        end
      end

      def autocomplete
        accounts = Account.where('item ILIKE ?', "%#{params[:query]}%")
                          .order(account_number: :asc)
                          .limit(10)
        response_success(accounts - accounts_exc, 'Data Ditemukan')
      end

      # GET /journals/1
      def show
        journal_serial = JournalSerializer.new(@journal)
        response_success(journal_serial, 'Data Ditemukan')
      end

      def create
        journal = Journal.new(journal_params.merge(created_by_id: current_user.id, office_id: current_user.office_id))
        journal_serializer = JournalSerializer.new(journal, root: false)

        if journal.save
          response_created(journal_serializer, 'Data Jurnal Tersimpan')
        else
          response_error(journal, 'Data Jurnal Gagal Tersimpan')
        end
      end

      def publish_journal
        data = Journals::PublishJournalService.new(data: params, type: params[:type]).execute
        response_ok(data)
      end

      # revert jurnal by transaction
      def revert_journal
        transaction_container = TransactionContainer.where(transaction_id: params[:transaction_id]).first
        data = Journals::RevertJournalService.new(transaction_container.journal_id).execute
        response_ok(data)
      end

      #revert jurnal repayment
      def revert_journal_repayment
        transaction_container = TransactionContainer.where(transaction_id: params[:transaction_id]).first
        journal_id_repayment = Journal.where("name LIKE ?", "%Pelunasan SGE #{transaction_container.sge}%").last.id
        data = Journals::RevertJournalService.new(journal_id_repayment).execute_revert_repayment
        response_ok(data)
      end

      # POST /journals
      private

      # Use callbacks to share common setup or constraints between actions.
      #

      def validate_params
        credit = 0
        debit = 0
        params[:journal_entries_attributes].each do |entry|
          debit += entry[:amount].to_i if entry[:transaction_type] == 'debit'
          credit += entry[:amount].to_i if entry[:transaction_type] == 'credit'
        end
        response_bad('Balance tidak valid, selisih debit dan kredit harus 0') unless (debit - credit).zero?
      end

      def set_journal
        @journal = Journal.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      def set_journals(_current_user = current_user)
        @journals = _current_user.office_type == 'head' ? Journal : Journal.where(office_id: _current_user.office_id)
        @journals = @journals.ransack(params[:q]).result
      end

      # Only allow a trusted parameter "white list" through.
      def journal_params
        params.require(:journal).permit(:name, :description, :publish_date, journal_entries_attributes:
          [:account_id, :amount, :document_number, :transaction_type, :description, :office_id, :ref_code, :office_code])
      end
    end
  end
end
