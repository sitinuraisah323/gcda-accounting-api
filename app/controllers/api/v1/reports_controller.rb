# report Controller
module Api
  module V1
    # report  Controller
    class ReportsController < ApplicationController
      before_action :set_report, only: [:show, :update, :destroy]

      # GET /report
      def index
        @reports = Report.page(params[:page] || 1).per(params[:per_page] || 10)
                         .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @reports = if params[:search]
                     @reports.search(params[:search])
                   else
                     @reports
                   end
        serial_reports = @reports.map { |reports| ReportSerializer.new(reports, root: false) }
        response_index(@reports, serial_reports)
      rescue StandardError => e
        response_bad(e)
      end

      # GET /report/1
      def show
        report_serial = ReportSerializer.new(@report)
        response_success(report_serial, 'Data Ditemukan')
      end

      # POST /report
      def create
        @report = Report.new(report_params.merge(created_by_id: current_user.id))
        @report_serial = ReportSerializer.new(@report)

        if @report.save
          response_created(@report_serial, 'Data Laporan Tersimpan')
        else
          response_error(@report, 'Data Laporan Gagal Tersimpan')
        end
      end

      # PATCH/PUT /report/1
      def update
        if @report.update(report_params.merge(updated_by_id: current_user.id))
          response_updated(@report, 'Data Laporan Terupdate')
        else
          response_error(@report, 'Data Laporan Gagal Terupdate')
        end
      end

      # DELETE /report/1
      def destroy
        return unless @report.destroy

        response_ok('Data report Terhapus')
        @report.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_report
        @report = Report.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def report_params
        params.require(:report).permit(:name, :description,
                                       report_coas_attributes: [:name, :coa_id, :phone_number, :_destroy])
      end
    end
  end
end
