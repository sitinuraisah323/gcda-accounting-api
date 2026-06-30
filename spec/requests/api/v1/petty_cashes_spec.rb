require 'swagger_helper'

RSpec.describe 'api/v1/petty_cashes', type: :request do
  path '/api/v1/petty_cashes/autocomplete' do
    get('autocomplete petty_cash') do
      tags 'Petty Cash'
      parameter name: :query, in: :query, type: :string, description: 'Search keyword'
      parameter name: :exclude, in: :form_data, schema: { type: :array, collectionFormat: 'multi',
                                                          items: { type: 'string' } }, allowReserved: true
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

  path '/api/v1/petty_cashes' do
    get('list petty_cashes') do
      tags 'Petty Cash'
      security [Bearer: {}]
      parameter name: :search, in: :query, type: :string, description: 'Search keyword'
      parameter name: :page, in: :query, type: :string, description: 'Page you want to navigate'
      parameter name: :per_page, in: :query, type: :string, description: 'The amount of data to be displayed', default: 10
      parameter name: :order_by, in: :query, type: :string, description: 'Attribute you want sort by', enum: [:account_number, :item, :created_at]
      parameter name: :order, in: :query, type: :string, description: 'Type of sorting', enum: [:asc, :desc]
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

    post('create petty_cash') do
      tags 'Petty Cash'
      security [Bearer: {}]
      parameter name: :petty_cash, in: :body, schema: {
        type: :object,
        example: {
          "petty_cash": {
            "name": 'Pembelian Pensil',
            "description": 'Pembelian Pensil 2B',
            "petty_cash_entries_attributes": [
              {
                "account_id": 45,
                "amount": 70_000_000,
                "transaction_type": 'debit',
                "description": 'Pembelian Pensil 2B',
                "ref_code": ''
              }
            ]
          }
        }
      }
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
