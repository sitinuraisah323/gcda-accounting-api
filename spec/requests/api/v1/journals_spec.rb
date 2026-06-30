require 'swagger_helper'

RSpec.describe 'api/v1/journals', type: :request do
  path '/api/v1/journals/autocomplete' do
    get('autocomplete petty_cash') do
      tags 'Journal'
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
  path '/api/v1/journals' do
    get('list journals') do
      tags 'Journal'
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

    post('Input Journal Entry') do
      tags 'Journal'
      security [Bearer: {}]
      parameter name: :journal, in: :body, schema: {
        type: :object,
        example: {
          "name": 'Pindah Buku Bank',
          "description": 'Pindah Buku Bank Ke Kas Operasional',
          "journal_entries_attributes": [
            {
              "account_id": 4,
              "amount": 70_000_000,
              "transaction_type": 'debit',
              "description": 'Pemindahan Bank Ke Kas Operasional',
              "ref_code": ''
            },
            {
              "account_id": 6,
              "amount": 70_000_000,
              "transaction_type": 'credit',
              "description": 'Pemasukan Bank Dari Setor Modal',
              "ref_code": ''
            }
          ]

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
