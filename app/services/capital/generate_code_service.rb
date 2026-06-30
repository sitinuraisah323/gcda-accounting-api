module Capital
  class GenerateCodeService
    def initialize(office_id:, _office_type: 'unit')
      @type = 'work-cap'
      @office_id = office_id
      @office_type = _office_type
    end

    def execute
      auth = Auth::AuthorizeService.new
      auth.get_master("number_formats/generate?type=#{@type}&office_id=#{@office_id}&office_type=#{@office_type}")
    rescue RestClient::NotFound, RestClient::BadRequest
      raise StandardError, 'Generate code gagal!'
    end
  end
end
