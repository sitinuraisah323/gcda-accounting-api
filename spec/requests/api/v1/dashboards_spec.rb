require 'swagger_helper'

RSpec.describe 'api/v1/dashboards', type: :request do
  path '/api/v1/dashboards' do
    get('show dashboard') do
      tags 'Dashboard'
      security [Bearer: {}]
      parameter name: :begin_date, in: :query, type: :string, description: 'Search keyword'
      parameter name: :end_date, in: :query, type: :string, description: 'Page you want to navigate'
      parameter name: :disbursement_is_monthly, in: :query, type: :boolean, description: 'true if you want a monthly report, false if you want daily report', default: false
      parameter name: :prolongation_is_monthly, in: :query, type: :boolean, description: 'true if you want a monthly report, false if you want daily report', default: false
      parameter name: :installment_is_monthly, in: :query, type: :boolean, description: 'true if you want a monthly report, false if you want daily report', default: false
      parameter name: :repayment_is_monthly, in: :query, type: :boolean, description: 'true if you want a monthly report, false if you want daily report', default: false
      parameter name: :income_is_monthly, in: :query, type: :boolean, description: 'true if you want a monthly report, false if you want daily report', default: false
      parameter name: :dpd_is_monthly, in: :query, type: :boolean, description: 'true if you want a monthly report, false if you want daily report', default: false
      response(200, 'successful') do
        after do |example|
          example.metadata[:response][:content] = {
            'application/json' => {
              example: JSON.parse(response.body, symbolize_names: true)
            }
          }
        end
        run_test!
      end
    end
  end
end
