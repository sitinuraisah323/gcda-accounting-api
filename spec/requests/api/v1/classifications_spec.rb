require 'swagger_helper'

RSpec.describe 'api/v1/classifications', type: :request do
  path '/api/v1/classifications/autocomplete' do
    get('Autocomplete Classification') do
      tags 'Classification'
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

  path '/api/v1/classifications' do
    get('List Classifications') do
      tags 'Classification'
      security [Bearer: {}]
      parameter name: :search, in: :query, type: :string, description: 'Search keyword'
      parameter name: :page, in: :query, type: :string, description: 'Page you want to navigate'
      parameter name: :per_page, in: :query, type: :string, description: 'The amount of data to be displayed', default: 10
      parameter name: :order_by, in: :query, type: :string, description: 'Attribute you want sort by', enum: [:name, :created_at, :province_id]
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

    post('create classification') do
      tags 'Classification'
      security [Bearer: {}]
      parameter name: :classification, in: :body, schema: {
        type: :body,
        properties: {
          name: { type: :string },
          prefix: { type: :string }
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

  path '/api/v1/classifications/{id}' do
    # You'll want to customize the parameter types...
    parameter name: 'id', in: :path, type: :string, description: 'id'

    get('show classification') do
      tags 'Classification'
      security [Bearer: {}]
      parameter name: :sub_classification, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          prefix: { type: :integer }
        },
        required: %w[name prefix]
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

    put('update Classification') do
      tags 'Classification'
      security [Bearer: {}]
      parameter name: :sub_classification, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          prefix: { type: :integer }
        },
        required: %w[name prefix]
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

    delete('delete classification') do
      tags 'Classification'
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
