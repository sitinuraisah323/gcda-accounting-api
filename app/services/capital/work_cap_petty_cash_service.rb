module Capital
  class WorkCapPettyCashService
    def initialize(work_cap:, current_user:)
      @work_cap = work_cap
      @current_user = current_user

      check_mutation
    end

    def check_mutation
      return if @work_cap.working_capital_mutation.present?

      @work_cap.update({
                         working_capital_mutation_attributes: {
                           mutation_type: 'head_to_unit',
                           transfer_method: 'direct',
                           amount: @work_cap.amount
                         }
                       })
    end

    def receive
      @work_cap.update(status: :done)
      update_journal
    end

    def update_journal
      Journals::JournalWorkCapPettyCashService.new(work_cap: @work_cap, current_user: @current_user).execute
    end
  end
end
