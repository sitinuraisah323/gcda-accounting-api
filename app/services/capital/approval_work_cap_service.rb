module Capital
  class ApprovalWorkCapService
    def initialize(work_cap_data:, office_id:)
      @work_cap = work_cap_data
      @office_id = office_id
    end

    def find_work_cap_approval
      @approval = @work_cap.working_capital_approvals.find_by(office_id: @office_id)
      @type == 'approve' ? approve : reject
      check_approval
    end

    def office_next
      case @approval.office_type
      when 'head'
        @office_before = 'region'
        @office_after = nil
      when 'region'
        @office_before = 'branch'
        @office_after = 'head'
      when 'branch'
        @office_before = nil
        @office_after = 'region'
      when 'unit'
        @office_before = nil
        @office_after = 'branch'
      end
    end

    def find_office_before
      office_next
      if %w[unit branch].include?(@approval.office_type)
        true
      else
        @work_cap.working_capital_approvals.find_by(office_type: @office_before).approval_status == 'approved'
      end
    end

    def approve
      raise StandardError, "Approval pada #{I18n.t @office_before} belum disetujui" unless find_office_before || @approval.office_type == 'branch'

      @approval.update_attributes(approval_status: :approved)
    end

    def reject
      @approval.update_attributes(approval_status: :rejected,
                                  rejected_reason: @rejected_reason)
      @work_cap.update_attributes(status: :rejected)
    end

    def check_approval
      res_rejected = @work_cap.working_capital_approvals.find_by(approval_status: :rejected)
      res_approved = @work_cap.working_capital_approvals.find_by(approval_status: :waiting)

      return unless res_rejected.nil?
      return unless res_approved.nil?

      @work_cap.update_attributes(status: :in_progress)
    end

    def petty_cash_approval
      return if @work_cap.capital_type == 'operational'
      return unless @work_cap.working_capital_approvals.find_by(approval_status: :rejected).nil?
      return unless @work_cap.working_capital_approvals.find_by(approval_status: :waiting).nil?
      
      @work_cap.update_attributes(status: :need_confirmation)
    end

    def execute(type, _rejected_reason = '')
      @type = type
      @rejected_reason = _rejected_reason
      find_work_cap_approval
      petty_cash_approval
      @office_after
    rescue StandardError => e
      e
    end
  end
end
