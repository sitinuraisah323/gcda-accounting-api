module JournalEntries
  # service class for office information
  class OfficeInformationService
    def initialize(office_id:)
      @office_id = office_id
    end

    def perform
      response = call_api
      return if response.nil?

      { office_name: response['unit_name'], office_code: response['unit_code'],
        branch_id: response['branch_id']['$oid'], branch_name: response['branch_name'],
        area_id: response['area_id']['$oid'], area_name: response['area_name'],
        regional_id: response['regional_id']['$oid'], regional_name: response['regional_name'] }
    end

    private

    def call_api
      response = RestClient.get "#{ENV['API_URL_MASTER']}/api/v1/offices/information/#{@office_id}"
    rescue RestClient::Unauthorized, RestClient::Forbidden, RestClient::ImATeapot, RestClient::NotFound
      nil
    else
      JSON.parse(response.body)
    end
  end
end
