module Cashier
  class CashBookUnitService
    def initialize(office_type, office_id)
      @office_type = office_type
      @office_id = office_id
    end

    def init_list
      @list = []
      response = RestClient.get "#{ENV['API_URL_MASTER']}/api/v1/unit_offices/by-office?office_type=#{@office_type}&office_id=#{@office_id}", {}
      response = JSON.parse(response.body)
      @response_list = response['data']
    rescue RestClient::Unauthorized, RestClient::Forbidden, RestClient::ImATeapot, RestClient::NotFound
      @response_list = {}
    end

    def assign_balance
      @response_list.each do |row|
        cash = DailyCash.where(office_id: row['unit_id']).last
        row['remaining_balance'] = cash ? cash.remaining_balance : 0
        @list.push(row)
      end
    end

    def execute
      init_list
      assign_balance
      @list
    end
  end
end
