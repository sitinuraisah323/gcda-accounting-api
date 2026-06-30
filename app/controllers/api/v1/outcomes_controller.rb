module Api
  module V1
    # controller class for outcomes
    class OutcomesController < ApplicationController
      def index
        @outcomes = Outcomes::QueryService.new(params: params).perform
        queries = @outcomes.page(params[:page] || 1).per(params[:per_page] || 10)
        serializer = queries.map { |query| OutcomeSerializer.new(query, root: false) }
        index_response(queries, serializer)
      end

      def categories
        queries = Outcomes::QueryCategoryService.new(name: params[:name]).perform
        serializer = queries.map { |query| OutcomeCategorySerializer.new(query, root: false) }
        response_success(serializer, :ok)
      end

      private

      def total(summary)
        { total_amount: summary }
      end

      def index_response(queries, serializer)
        respond_to do |format|
          filename = "attachment; filename=laporan-pengeluaran-#{Date.today}.xlsx"
          format.xlsx do
            response.headers['Content-Disposition'] = filename
          end
          format.json do
            response_index(queries, serializer, total(@outcomes.sum(&:amount)))
          end
        end
      end
    end
  end
end
