module Api
  module V1
    # controller class for revenues
    class RevenuesController < ApplicationController
      def index
        @revenues = Revenues::QueryService.new(params: params).perform
        queries = @revenues.page(params[:page] || 1).per(params[:per_page] || 10)
        serializer = queries.map { |query| RevenueSerializer.new(query, root: false) }
        index_response(queries, serializer)
      end

      def categories
        queries = Revenues::QueryCategoryService.new(name: params[:name]).perform
        serializer = queries.map { |query| RevenueCategorySerializer.new(query, root: false) }
        response_success(serializer, :ok)
      end

      private

      def total(summary)
        { total_amount: summary }
      end

      def index_response(queries, serializer)
        respond_to do |format|
          filename = "attachment; filename=laporan-pendapatan-#{Date.today}.xlsx"
          format.xlsx do
            response.headers['Content-Disposition'] = filename
          end
          format.json do
            response_index(queries, serializer, total(@revenues.sum(&:amount)))
          end
        end
      end
    end
  end
end
