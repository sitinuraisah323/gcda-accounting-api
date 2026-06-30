# Cable
module ApplicationCable
  # Cable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      response = RestClient.get "#{ENV['AUTH_URL']}/api/v1/me", { Authorization: request.params[:token] }
    rescue RestClient::Unauthorized, RestClient::Forbidden
      'unauthourize'
    rescue RestClient::ImATeapot
      'timeout'
    else
      data_user = JSON.parse(response.body)['user']
      data_user['id'] = data_user['_id']['$oid'].to_s
      data_user.delete('_id')
      JSON.parse(data_user.to_json, object_class: User)
    end
  end
end
