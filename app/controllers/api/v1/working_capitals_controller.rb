module Api
  module V1
    class WorkingCapitalsController < ApplicationController
      before_action :set_working_capital, only: [:show, :update, :destroy, :publish, :approve, :reject, :approval_show]
      before_action :assign_approval_index, only: :approval_index
      before_action :assign_history_index, only: [:history_index, :export_history]
      before_action :unit?, only: [:approval_show, :approval_index, :approve, :reject]

      # GET /working_capital
      def history_index
        render_index
      end

      def export_history
        respond_to do |format|
          format.xlsx do
            @current_user = current_user
            @data_export = if params[:order_by].present?
                             @working_capitals.order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
                           else
                             @working_capitals
                           end
            render xlsx: 'work_cap_history',
                   template: 'xlsx/work_cap_history.xlsx.axlsx'
          end
          format.json { render_index }
        end
      end

      def approval_index
        render_index
      end

      def approval_show
        @working_capital.office_type = current_user.office_type
        @working_capital = WorkCapIndexApprovalSerializer.new(@working_capital, root: false)
        response_success(@working_capital, 'Data Ditemukan')
      end

      # GET /working_capital/status
      def status
        work_cap = WorkingCapital.find_by(requested_office_id: current_user.office_id, status: [:draft, :in_progress, :waiting_approval])
        return response_bad('Tidak ada Modal Kerja diajukan') if work_cap.nil?

        work_cap = WorkingCapitalSerializer.new(work_cap, root: false)
        response_success(work_cap, 'Data Modal Kerja ditemukan')
      end

      def show
        @working_capital = WorkingCapitalSerializer.new(@working_capital, root: false)
        response_success(@working_capital, 'Data Ditemukan')
      end

      # POST /working_capital
      def create
        return response_bad('Modal Kerja Hanya Kantor Unit') unless current_user.office_type == 'unit'
        return response_bad('Pengajuan Petty Cash Telah Mencapai Limit') if limit_exceeded?

        @working_capital = WorkingCapital.new(working_capital_params.merge(mutation_hash))
        @working_capital_serial = WorkingCapitalSerializer.new(@working_capital)
        if @working_capital.save
          response_created(@working_capital_serial, 'Data Permintaan Tersimpan')
        else
          response_error(@working_capital, 'Data Permintaan Gagal Tersimpan')
        end
      rescue StandardError
        response_bad('Ada kesalahan sistem, silahkan hubungi Admin')
      end

      def mutation_hash
        {
          created_by_id: current_user.id,
          requested_office_id: current_user.office_id,
          requested_office_name: current_user.office_name,
          office_type: current_user.office_type,
          # working_capital_mutation_attributes: {
          #   mutation_type: 'head_to_unit',
          #   transfer_method: 'direct',
          #   amount: working_capital_params[:amount]
          # }
        }
      end

      def publish
        response_bad('Modal Kerja Sudah Terpublish') if @working_capital.status == 'waiting_approval'
        @working_capital.assign_approvals
        @working_capital.status = 'waiting_approval'
        send_notification(notification_hash)
        response_success(WorkingCapitalSerializer.new(@working_capital, root: false), 'Modal Kerja Terpublish') if
          @working_capital.save
      end

      def approve
        res = Capital::ApprovalWorkCapService.new(work_cap_data: @working_capital, office_id: current_user.office_id)
        res = res.execute('approve')

        if %w[head region branch].include?(res)
          send_approval_notification(res)
          response_ok('Approval berhasil')
        elsif res.nil?
          send_approval_notification(res)
          response_ok('Approval berhasil')
        end
        # res.nil? ? response_ok('Approval berhasil') : response_ok('Approval Berhasil')
      end

      def reject
        res = Capital::ApprovalWorkCapService.new(work_cap_data: @working_capital, office_id: current_user.office_id)
        res = res.execute('reject', params[:reason])
        res.nil? ? response_ok('Unaprove berhasil') : response_bad(res)
      end

      # PATCH/PUT /working_capital/1
      def update
        response_bad('Modal Kerja Sudah Terpublish') if @working_capital.status == 'waiting_approval'
        if @working_capital.update(working_capital_params.merge(updated_by_id: current_user.id))
          response_updated(@working_capital, 'Data Permintaan Terupdate')
        else
          response_error(@working_capital, 'Data Permintaan Gagal Terupdate')
        end
      end

      # DELETE /working_capital/1
      def destroy
        return unless @working_capital.destroy

        response_ok('Data Moker Terhapus')
        @working_capital.update(deleted_by_id: current_user.id)
      end

      private

      def send_approval_notification(office_after = nil)
        notification_hash = Capital::NotificationWorkcapService.new(work_cap: @working_capital,
                                                                    office_after: office_after,
                                                                    action: 'approve')
        send_notification(notification_hash.execute)
      end

      def unit?
        # response_bad('Menu Approval Bukan untuk Kantor Unit') if current_user.office_type == 'unit'
      end

      def assign_approval_index
        @working_capitals = if current_user.office_type == 'head'
                              WorkingCapital.where.not(status: :draft)
                            else
                              WorkingCapital.where('? = ANY(office_allowed)',
                                                   current_user.office_id).where.not(status: :draft)
                            end
        @working_capitals = @working_capitals.ransack(params[:q]).result
        @work_cap_serializer = WorkCapIndexApprovalSerializer
      end

      def assign_history_index
        @working_capitals = if current_user.position == 'siscab'
                              WorkingCapital.where(requested_office_id: current_user.office_id)
                            else
                              WorkingCapital.all
                            end
        @working_capitals = @working_capitals.ransack(params[:q]).result
        @work_cap_serializer = WorkingCapitalIndexSerializer
      end

      def render_index
        @working_capitals = @working_capitals.page(params[:page] || 1).per(params[:per_page] || 10)
                                             .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")

        @all_mutations = @working_capitals
        serial_working_capitals = @working_capitals.map do |working_capital|
          working_capital.office_type = current_user.office_type
          @work_cap_serializer.new(working_capital, root: false)
        end
        response_index(@working_capitals, serial_working_capitals)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      # Use callbacks to share common setup or constraints between actions.
      def set_working_capital
        @working_capital = WorkingCapital.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def working_capital_params
        params.require(:working_capital).permit(:amount, :attachment, :capital_type, :cash_from)
      end

      def notification_hash
        {
          offices: [
            {
              office_id: current_user.branch.to_s,
              role: 'SC'
            },
            {
              office_id: current_user.branch.to_s,
              role: 'KC'
            }
          ],
          type: 'siscab',
          subject: 'Modal Kerja',
          body: 'Ada Modal Kerja Perlu Disetujui',
          actions: {
            module: 'workcap'
          },
          url: "#{ENV['SISCAB_URL']}/app/"
        }
      end

      def approval_params
        params.require(:working_capital).permit(:type, :sender_office_id, :transfer_method)
      end

      def limit_exceeded?
        return if working_capital_params[:capital_type] == 'operational'
        unit = get_master("/unit_offices/#{current_user.office_id}")['data']
        current_petty_cash = PettyCash.where(office_id: current_user.office_id).last

        (working_capital_params[:amount].to_i + current_petty_cash.try(:remaining_balance).to_i) > unit['limit_petty_cash'].to_i
      end
    end
  end
end
