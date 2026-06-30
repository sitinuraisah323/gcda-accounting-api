module Journals
  # Journal Service
  class JournalService
    def initialize(data:, type:)
      @journal_type = type
      @journal_data = data
      @auth ||= Auth::AuthorizeService.new
    end

    def check_region_code
      cache = ActiveSupport::Cache::RedisCacheStore.new
      unless cache.exist?("region_code/#{@journal_data['office_id']}")
        region_code = begin
          @auth.get_office("offices/#{@journal_data['office_id']}?office_type=unit")['offices']['data']['region_code']
                      rescue StandardError
                        '01'
        end
        cache.write("region_code/#{@journal_data['office_id']}", region_code)
      end
      cache.read("region_code/#{@journal_data['office_id']}")
    end

    def find_account(account_number)
      Account.find_by(account_number: account_number, code: check_region_code).try(:id)
    rescue StandardError
      ''
    end

    def create_transaction_container
      transaction = TransactionContainer.find_or_create_by(transaction_id: @journal_data['id'].to_i)
      transaction.update(accrual_order: 0) if %w[repayment prolongation].include?(@journal_data['transaction_type'])
    end

    def publish_journal(journal_hash)
      # journal = Journal.find_by(name: journal_hash[:name], office_id: journal_hash[:office_id])
      journal = Journal.where(
        name: journal_hash[:name],
        office_id: journal_hash[:office_id],
        publish_date: Date.today,
        transaction_id: journal_hash[:transaction_id],
        transaction_type: journal_hash[:transaction_type]
      ).first
      return 'saved' if Journal.create(journal_hash) && journal.nil?

      # journal = Journal.find_or_create_by(name: journal_hash[:name], office_id: journal_hash[:office_id])
      # 'saved' if journal.update(journal_hash)

      # journal = Journal.new(journal_hash)
      # 'saved' if journal.save
    end

    def check_transaction_type
      case @journal_data['transaction_type']
      when 'repayment'
        JournalRepaymentService.new(data: @journal_data, type: @journal_type).execute
      end
    end

    def execute
      journal_hash = case @journal_type
                     when 'cashout'
                       JournalCashoutService.new(data: @journal_data, type: @journal_type).execute
                     when 'transaction'
                       check_transaction_type
                     end
      publish_journal(journal_hash)
    rescue StandardError => e
      e
    end
  end
end
