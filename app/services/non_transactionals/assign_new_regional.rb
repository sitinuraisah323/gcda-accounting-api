module NonTransactionals
  # sevice for assign new regional id
  class AssignNewRegional
    def initialize(non_transactional_id:, region_id:, region_name:)
      @non_transactional = NonTransactional.find non_transactional_id
      @region_id = region_id
      @region_name = region_name
    end

    def perform
      return if already_exists?

      new_transactional_item = @non_transactional.non_transactional_items.new(item_params)
      return if new_transactional_item.account_id.nil?

      new_transactional_item.save
    end

    private

    def already_exists?
      @non_transactional.non_transactional_items.where(region_id: @region_id).present?
    end

    def item_params
      {
        region_id: @region_id,
        region_name: @region_name,
        account_id: find_account.try(:id)
      }
    end

    def find_account
      other_regional = @non_transactional.non_transactional_items
                                         .where.not(region_id: @region_id).last
      return if other_regional.nil?

      item = other_regional.account.try(:item).gsub('GCDA', @region_name)
      return if item.nil?

      Account.where(item: item).last
    end
  end
end

# NonTransactionals::AssignNewRegional.new(non_transactional_id: nts.first.id, region_id: '60b48cd6e64d1e7cb04bfc6a', region_name: 'GCAM').perform
