# Helper Module
module Helpers
  # Code Setter Service
  class IndexSetterService
    attr_accessor :records, :serialized_records,
                  :ransacked_records, :serialized_records, :paginated_records

    def initialize(records:, params: '', serializer: '')
      @records = records
      @serializer = serializer
      @params = params
      @ransacked_records = records.ransack(params[:q]).result
      @paginated_records = paginate_records
      @serialized_records = serialize_records
    end

    def paginate_records(records: @ransacked_records)
      records.page(@params[:page] || 1).per(@params[:per_page] || 10)
             .order("#{@params[:order_by] || 'created_at'} #{@params[:order] || 'desc'}")
    end

    def serialize_records(records: @paginated_records)
      records.map do |record|
        @serializer.new(record, root: false)
      end
    end
  end
end
