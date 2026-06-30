module Api
  module V1
    # WokCap Statement Controller
    class WorkingCapitalStatementsController < WorkingCapitalsController
      before_action :set_working_capital, only: [:receive, :publish_from_head, :publish_from_unit, :sender_confirmation]
      before_action :is_head, only: :publish_from_head
      before_action :is_authorized, only: :receive
      before_action :is_ready, only: :publish_from_head
      before_action :is_done, only: [:receive, :publish_from_head, :publish_from_unit]

      def index
        @mutations = if current_user.office_type == 'unit'
                       WorkingCapitalMutation.where(sender_office_id: current_user.office_id)
                                             .or(WorkingCapitalMutation.where(receiving_office_id: current_user.office_id))
                     else
                       WorkingCapitalMutation.all
                     end
        params[:q] ||= {}
        params[:q][:created_at_lteq] = params[:q][:created_at_lteq].to_date.end_of_day if params[:q][:created_at_lteq].present?

        @mutations = @mutations.ransack(params[:q]).result
        @all_mutations = @mutations
        @mutations = @mutations.page(params[:page] || 1).per(params[:per_page] || 10)
                               .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        serial_mutations = @mutations.map do |mutation|
          mutation.office_id = current_user.office_id
          WorkcapMutationSerializer.new(mutation, root: false)
        end

        respond_to do |format|
          format.xlsx do
            render xlsx: 'work_cap_mutation',
                   template: 'xlsx/working_capital.xlsx.axlsx'
          end
          format.json { response_index(@mutations, serial_mutations) }
        end
      end

      def show
        response_success(WorkcapMutationSerializer.new(@mutation, root: false), 'Data Ditemukan')
      end

      def publish_from_head
        return response_bad('Statement Sudah pernah Dibuat') if @working_capital.status == 'need_confirmation'

        set_mutation(from_head_params)
        # Publish Journal Service Here
        return response_ok('Publish Modal Kerja Berhasil') if @mutation_service.send_from_head
      rescue StandardError => e
        response_bad(e)
      end

      def publish_from_unit
        return response_bad('Statement Sudah pernah Dibuat') if @working_capital.status == 'need_confirmation'

        # Publish Journal Service Here
        set_mutation(from_unit_params)

        return response_ok('Publish Modal Kerja Berhasil') if @mutation_service.send_from_unit
      rescue StandardError => e
        response_bad(e)
      end

      def sender_confirmation
        return response_bad('Statement Sudah pernah Dibuat') if @working_capital.status == 'need_confirmation'

        return response_ok('Publish Modal Kerja Berhasil') if
          @working_capital.update(status: :need_confirmation) &&
          @working_capital.working_capital_mutation.update(confirmation_params.merge(status: :waiting,
                                                                                     mutate_by_id: current_user.id,
                                                                                     mutate_by_name: "#{current_user.first_name} #{current_user.last_name}"))
      rescue StandardError => e
        response_bad(e)
      end

      def receive
        return response_bad('Statement Belum Dibuat') unless @working_capital.status == 'need_confirmation'

        # Publish Journal Service Here
        set_mutation(receive_params)
        # journal = Journals::JournalWorkingCapitalService.new(work_cap: @working_capital, amount: bank_statement_params[:amount])
        return response_ok('Statement Modal Kerja Berhasil') if @mutation_service.receive
      rescue StandardError => e
        response_bad(e)
      end

      def export; end

      private

      def set_mutation(params)
        if @working_capital.capital_type == 'operational'
          @mutation_service = Capital::WorkCapMutationService.new(work_cap: @working_capital, current_user: current_user, params: params)
        else
          @mutation_service = Capital::WorkCapPettyCashService.new(work_cap: @working_capital, current_user: current_user)
        end
      end

      def set_workcap_mutation
        @mutation = WorkingCapitalMutation.find(params[:id])
      rescue StandardError
        response_bad('Data Tidak Ditemukan')
      end

      def is_authorized
        response_bad('Hanya untuk Kantor Unit Yang Berwenang') unless @working_capital.requested_office_id == current_user.office_id
      end

      def is_head
        response_bad('Publish Hanya bisa dilakukan Oleh Kantor Pusat') unless current_user.office_type == 'head'
      end

      def is_ready
        response_bad('Moker Belum disetujui') if @working_capital.status == 'waiting_approval'
      end

      def is_done
        response_bad('Pengajuan Modal Kerja SUdah Selesai') if @working_capital.status == 'done'
      end

      def bank_statement_params
        params.require(:bank_statement).permit(:amount, :attachment, :description)
      end

      def from_head_params
        params.require(:working_capital_mutation).permit(:amount, :sender_attachment, :transfer_method)
      end

      def from_unit_params
        params.require(:working_capital_mutation).permit(:amount, :sender_office_id, :sender_office_name, :transfer_method,
                                                         :sender_office_code)
      end

      def confirmation_params
        params.require(:working_capital_mutation).permit(:sender_attachment)
      end

      def receive_params
        params.require(:working_capital_mutation).permit(:recipient_attachment)
      end
    end
  end
end
