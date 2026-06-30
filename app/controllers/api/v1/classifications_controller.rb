module Api
  module V1
    # COA Controller
    class ClassificationsController < ApplicationController
      before_action :set_classification, only: [:show, :destroy]
      skip_before_action :current_user, only: :autocomplete

      def index
        @classifications = Classification.page(params[:page] || 1).per(params[:per_page] || 10)
                                         .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'asc'}")
        @classifications = if params[:search]
                             @classifications.where('name ILIKE ?', "%#{params[:search]}%")
                           else
                             @classifications
                           end
        serial_classifications = @classifications.map { |classifications| ClassificationSerializer.new(classifications, root: false) }
        response_index(@classifications, serial_classifications)
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @classification = Classification.where('name ILIKE ?', "%#{params[:query]}%")
                                        .order(name: :asc)
                                        .limit(10)
        response_success(@classification, 'Data Ditemukan')
      end

      # GET /classification/1
      def show
        @classification = ClassificationSerializer.new(@classification)
        response_success(@classification, 'Data Ditemukan')
      end

      # POST /classification
      def create
        @classification = Classification.new(classification_params.merge(created_by_id: current_user.id))
        @classification_serial = ClassificationSerializer.new(@classification)

        if @classification.save
          response_created(@classification_serial, 'Data COA Tersimpan')
        else
          response_error(@classification, 'Data COA Gagal Tersimpan')
        end
      end

      # PATCH/PUT /classification/1
      def update
        return response_bad('Klasifikasi tidak bisa diupdate karena sudah terkunci') if @classification.locked == true

        if @classification.update(classification_params.merge(updated_by_id: current_user.id))
          response_updated(@classification, 'Data COA Terupdate')
        else
          response_error(@classification, 'Data COA Gagal Terupdate')
        end
      end

      # DELETE /classification/1
      def destroy
        return response_bad('Klasifikasi tidak bisa dihapus karena sudah terkunci') if @classification.locked == true
        return unless @classification.destroy

        response_ok('Data classification Terhapus')
        @classification.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_classification
        @classification = Classification.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def classification_params
        params.require(:classification).permit(:name, :prefix)
      end
    end
  end
end
