# Helper Module
module Helpers
  # Code Setter Service
  class UpdateRegionalIdService
    def initialize()
      @auth = Auth::AuthorizeService.new
    end

    def execute
      units = @auth.get_master('unit_offices/?per_page=200')['data']
      units.each do |unit|
        NonTransactionalTransaction.where(office_id: unit['id'])
          .update_all(region_id: unit['region_id'], area_id: unit['area_id'])
      end
    end
  end
end
