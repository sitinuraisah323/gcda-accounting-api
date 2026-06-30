module Api
  module V1
    class WidgetsController < ApplicationController
      def cash_balance
        balance = DailyCash.where(office_id: params[:office_id]).last.try(:remaining_balance) || 0
        render json: { remaining_balance: balance }, status: 200
      end
    end
  end
end
