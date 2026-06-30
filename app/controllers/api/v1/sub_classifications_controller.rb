module Api
  module V1
    # COA Controller
    class SubClassificationsController < ApplicationController
      before_action :set_sub_classification, only: [:show, :destroy]
      skip_before_action :current_user, only: [:autocomplete, :autocomplete_for_account]

      def index
        @sub_classifications = SubClassification.find_all_by_generation(0).page(params[:page] || 1).per(params[:per_page] || 10)
                                                .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'asc'}")
        @sub_classifications = if params[:search]
                                 @sub_classifications.where('name ILIKE ?', "%#{params[:search]}%")
                               else
                                 @sub_classifications
                               end
        serial_sub_classifications = @sub_classifications.map { |sub_classifications| SubClassificationSerializer.new(sub_classifications, root: false) }
        response_index(@sub_classifications, serial_sub_classifications)
      rescue StandardError => e
        response_bad(e)
      end

      def autocomplete
        @sub_classifications = SubClassification.where('name ILIKE ?', "%#{params[:query]}%")
                                                .order(prefix: :asc)
                                                .limit(10)
        @sub_classifications -= @sub_classifications.find_all_by_generation(1)
        response_success(@sub_classifications, 'Data Ditemukan')
      end

      def autocomplete_for_account
        @sub_classifications = SubClassification.find_all_by_generation(1).where('name ILIKE ?', "%#{params[:query]}%")
                                                .order(prefix: :asc)
                                                .limit(10)
        response_success(@sub_classifications, 'Data Ditemukan')
      end

      # GET /sub_classification/1
      def show
        @sub_classification = SubClassificationSerializer.new(@sub_classification)
        response_success(@sub_classification, 'Data Ditemukan')
      end

      # POST /sub_classification
      def create
        @sub_classification = SubClassification.new(sub_classification_params.merge(created_by_id: current_user.id))
        @sub_classification_serial = SubClassificationSerializer.new(@sub_classification)

        if @sub_classification.save
          response_created(@sub_classification_serial, 'Data COA Tersimpan')
        else
          response_error(@sub_classification, 'Data COA Gagal Tersimpan')
        end
      end

      # DELETE /sub_classification/1
      def destroy
        return response_bad('Sub Klasifikasi tidak bisa dihapus karena sudah terkunci') if @sub_classification.locked == true
        return unless @sub_classification.destroy

        response_ok('Data sub_classification Terhapus')
        @sub_classification.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_sub_classification
        @sub_classification = SubClassification.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def sub_classification_params
        params.require(:sub_classification).permit(:name, :parent_id, :classification_id)
      end
    end
  end
end
