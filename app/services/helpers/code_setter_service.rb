# Helper Module
module Helpers
  # Code Setter Service
  class CodeSetterService
    def initialize(office_id)
      @office_id = office_id
      @cache = ActiveSupport::Cache::RedisCacheStore.new
      @auth ||= Auth::AuthorizeService.new
    end

    def set_office
      @auth.get_office("offices/#{@office_id}?office_type=unit")
    rescue StandardError
      nil
    end

    def code_reader(code_type)
      if @cache.exist?("#{code_type}/#{@office_id}")
        @cache.read("#{code_type}/#{@office_id}")
      else
        code = set_office['offices']['data'][code_type]

        @cache.write("#{code_type}/#{@office_id}", code)
        code
      end
    end

    def call_office_code
      code_reader('office_code')
    end

    def call_region_code
      code_reader('region_code')
    end

    def call_region_id
      code_reader('region')
    end
  end
end
