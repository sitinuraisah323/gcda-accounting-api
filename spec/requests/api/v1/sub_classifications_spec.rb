require 'swagger_helper'

RSpec.describe 'api/v1/sub_classifications', type: :request do
  path '/api/v1/sub_classifications/autocomplete' do
    get('autocomplete sub_classification') do
      tags 'SubClassification'
      parameter name: :query, in: :query, type: :string, description: 'keyword you want to search'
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

  path '/api/v1/sub_classifications/autocomplete/account' do
    get('autocomplete sub_classification for account creation') do
      tags 'SubClassification'
      parameter name: :query, in: :query, type: :string, description: 'keyword you want to search'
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

  path '/api/v1/sub_classifications' do
    get('list sub_classifications') do
      tags 'SubClassification'
      security [Bearer: {}]
      parameter name: :search, in: :query, type: :string, description: 'Search keyword'
      parameter name: :page, in: :query, type: :string, description: 'Page you want to navigate'
      parameter name: :per_page, in: :query, type: :string, description: 'The amount of data to be displayed', default: 10
      parameter name: :order_by, in: :query, type: :string, description: 'Attribute you want sort by', enum: [:name, :created_at, :prefix]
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

    post('create sub_classification') do
      tags 'SubClassification'
      security [Bearer: {}]
      parameter name: :sub_classification, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          classification_id: { type: :integer },
          parent_id: { type: :integer }
        },
        required: :name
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

  path '/api/v1/sub_classifications/{id}' do
    # You'll want to customize the parameter types...
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show sub_classification') do
      tags 'SubClassification'
      security [Bearer: {}]
      response(200, 'successful') do
        let(:id) { '123' }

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

    patch('update sub_classification') do
      tags 'SubClassification'
      security [Bearer: {}]
      parameter name: :sub_classification, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          classification_id: { type: :integer },
          parent_id: { type: :integer }
        },
        required: %w[name province_id]
      }
      response(200, 'successful') do
        let(:id) { '123' }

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

    delete('delete sub_classification') do
      tags 'SubClassification'
      security [Bearer: {}]
      response(200, 'successful') do
        let(:id) { '123' }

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
