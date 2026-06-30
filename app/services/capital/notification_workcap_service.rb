module Capital
  class NotificationWorkcapService
    def initialize(work_cap:, action:, office_after: nil)
      @office_after = office_after
      @action = action
      @work_cap = work_cap
      @office_after_id = @work_cap.working_capital_approvals.find_by(office_type: @office_after).try(:office_id)
      generate_roles
      generate_office_after
    end

    def generate_roles
      @roles = case @office_after
               when 'head'
                 %w[KP SUPER ADM]
               when 'region'
                 %w[SW KW ADM]
               else
                 []
               end
    end

    def generate_office_after
      @roles = @roles.map do |role|
        {
          office_id: @office_after_id,
          role: role
        }
      end
    end

    def approval_hash
      {
        offices: @roles,
        type: @office_after == 'head' ? 'sispus' : 'siscab',
        subject: 'Modal Kerja',
        body: "Ada Modal Kerja Perlu Ditindaklanjuti dari Unit #{@work_cap.try(:requested_office_name)}",
        actions: {
          module: 'workcap'
        },
        url: @office_after == 'head' ? '/app/approval/workcap' : '/app/workcap/approval'
      }
    end

    def reject_hash
      {
        offices: @roles,
        type: @office_after == 'head' ? 'sispus' : 'siscab',
        subject: 'Modal Kerja',
        body: 'Ada Modal Kerja Perlu Disetujui',
        actions: {
          module: 'workcap'
        },
        url: @office_after == 'head' ? '/app/approval/workcap' : '/app/workcap/approval'
      }
    end

    def execute
      if @action == 'approve'
        approval_hash
      else
        reject_hash
      end
    end
  end
end
