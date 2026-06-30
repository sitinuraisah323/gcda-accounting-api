module Capital
  class WorkCapMutationService
    def initialize(work_cap:, current_user:, params:)
      @work_cap = work_cap
      @current_user = current_user
      @params = params
      @params[:amount] = @params[:amount].to_s.gsub(',', '').to_i

      # check_mutation
    end

    # def check_mutation
    #   return if @work_cap.working_capital_mutation.present?

    #   @work_cap.update({
    #                      working_capital_mutation_attributes: {
    #                        mutation_type: 'head_to_unit',
    #                        transfer_method: 'direct',
    #                        amount: @work_cap.amount
    #                      }
    #                    })
    # end

    def is_approve
      approval = @work_cap.working_capital_approvals.find_by(office_type: @current_user.office_type, approval_status: 'approved')
      approval.nil?
    end

    def is_ready
      return unless is_approve && @work_cap.working_capital_mutation.nil?

      raise StandardError, 'Approval Belum Dilakukan / Sudah Ada Mutasi Sebelumnya'
    end

    def send_from_unit
      is_ready
      check_cash_balance
      @added = {
        status: :mandating,
        mutation_type: :unit_to_unit
      }
      update_mutation_on_send(mutation_hash)
    end

    def check_cash_balance
      daily_cash = DailyCash.where(office_id: @params[:sender_office_id]).last

      raise StandardError, 'Saldo Unit Pengirim Kurang' if (daily_cash.try(:remaining_balance).to_i - @params[:amount].to_i).negative?
    end

    def send_from_head
      is_ready
      @added = {
        sender_office_id: @current_user.office_id,
        sender_office_code: @current_user.office_code,
        status: :waiting,
        mutation_type: :head_to_unit
      }
      update_mutation_on_send(mutation_hash, { status: :need_confirmation })
    end

    def receive
      update_journal
      @journal.execute
      @work_cap.update(status: :done)
      @work_cap.working_capital_mutation.update(@params.merge(status: :done, amount: @work_cap.amount)) ? true : false
    end

    def update_journal
      @journal = Journals::JournalWorkingCapitalService.new(work_cap: @work_cap, current_user: @current_user,
                                                            amount: @work_cap.working_capital_mutation.try(:amount))
    end

    def update_mutation_on_send(hash, _added = {})
      @work_cap.update({ working_capital_mutation_attributes: @params.merge(hash) }.merge(_added))
    end

    def mutation_hash
      {
        mutate_by_id: @current_user.id,
        mutate_by_name: "#{@current_user.first_name} #{@current_user.last_name}",
        publish_date: Date.today,
        receiving_office_id: @work_cap.requested_office_id,
        receiving_office_name: @work_cap.requested_office_name
      }.merge(@added)
    end
  end
end
