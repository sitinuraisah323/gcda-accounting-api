module Api
  module V1
    # COA Controller
    class UserController < ApplicationController
      def show
        render json: {
          name: "#{current_user.first_name} #{current_user.last_name}",
          office_name: current_user.office_name
        }
      end
    end
  end
end
