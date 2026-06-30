module Capital
  # Working Capital
  class AssignWorkCapPettyCashApprovalService
    def initialize(office_id:, amount:, _office_type: 'unit')
      @office_type = _office_type
      @office_id = office_id
      @offices_parent = assign_offices_parent
      @approvals_arr = []
      @amount = amount
    end

    def assign_offices_parent
      auth = Auth::AuthorizeService.new
      auth.get_master("offices/#{@office_id}?office_type=#{@office_type}")['offices']['data']
    rescue RestClient::NotFound, RestClient::BadRequest
      raise StandardError, 'Kantor gagal ditemukan'
    end

    def assign_approvals
      case @amount
      when 0..250_000
        @approvals_office = %w[unit]
      when 250_000..1_000_000
        @approvals_office = %w[unit region]
      else
        @approvals_office = %w[unit region head]
      end
    end

    def assign_approvals_arr
      @approvals_office.each do |office_type|
        @approvals_arr.push({
                              office_id: @offices_parent[office_type]['$oid'],
                              office_type: office_type,
                              office_name: @offices_parent["#{office_type}_name"]
                            })
      end
    end

    def assign_office_allowed
      @office_allowed = []
      @approvals_office.each do |office_type|
        @office_allowed.push(@offices_parent[office_type]['$oid'])
      end
    end

    def execute
      assign_approvals
      assign_approvals_arr
      assign_office_allowed
      {
        approvals: @approvals_arr,
        office_allowed: @office_allowed
      }
    end
  end
end
