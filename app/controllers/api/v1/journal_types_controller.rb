module Api
  module V1
    # COA Controller
    class JournalTypesController < ApplicationController
      before_action :set_journal_type, only: [:show, :update, :destroy]

      def index
        @journal_types = JournalType.page(params[:page] || 1).per(params[:per_page] || 10)
                                    .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @journal_types = if params[:search]
                           @journal_types.search(params[:search])
                         else
                           @journal_types
                         end
        serial_journal_types = @journal_types.map { |journal_types| JournalTypeSerializer.new(journal_types, root: false) }
        response_index(@journal_types, serial_journal_types)
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @journal_type = JournalType.where('name ILIKE ?', "%#{params[:query]}%")
                                   .order(name: :asc)
                                   .limit(10)
        response_success(@journal_type, 'Data Ditemukan')
      end

      # GET /journal_type/1
      def show
        @journal_type = JournalTypeSerializer.new(@journal_type)
        response_success(@journal_type, 'Data Ditemukan')
      end

      # POST /journal_type
      def create
        @journal_type = JournalType.new(journal_type_params.merge(created_by_id: current_user.id))
        @journal_type_serial = JournalTypeSerializer.new(@journal_type)

        if @journal_type.save
          response_created(@journal_type_serial, 'Data Tipe Jurnal Tersimpan')
        else
          response_error(@journal_type, 'Data Tipe Jurnal Gagal Tersimpan')
        end
      end

      # PATCH/PUT /journal_type/1
      def update
        if @journal_type.update(journal_type_params.merge(updated_by_id: current_user.id))
          response_updated(@journal_type, 'Data Tipe Jurnal Terupdate')
        else
          response_error(@journal_type, 'Data Tipe Jurnal Gagal Terupdate')
        end
      end

      # DELETE /journal_type/1
      def destroy
        return unless @journal_type.destroy

        response_ok('Data journal_type Terhapus')
        @journal_type.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_journal_type
        @journal_type = JournalType.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def journal_type_params
        params.require(:journal_type).permit(:name, :prefix, :description)
      end
    end
  end
end
