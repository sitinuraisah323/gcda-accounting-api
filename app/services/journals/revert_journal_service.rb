module Journals
  class RevertJournalService
    def initialize(journal_id)
      @journal = Journal.find(journal_id)
    end

    def journal_entry_hash
      journal_entries = []
      @journal.journal_entries.each do |entry|
        journal_entries.push({
                               account_id: entry.account_id,
                               ref_code: entry.ref_code,
                               description: "Pembatalan #{entry.description}",
                               transaction_type: entry.transaction_type == 'credit' ? :debit : :credit,
                               amount: entry.amount,
                               office_id: entry.office_id,
                               daily_cash_id: entry.daily_cash_id,
                               document_number: entry.document_number
                             })
      end
      journal_entries
    end

    def journal_hash
      {
        name: "Pembatalan #{@journal.name}",
        description: "Pembatalan #{@journal.description}",
        publish_date: Date.today,
        journal_entries_attributes: journal_entry_hash
      }
    end

    def execute
      Journal.new(journal_hash).save
    end

    def journal_entry_revert_repayment_hash
      journal_revert_repayment = []
      @journal.journal_entries.each do |entry|
        journal_revert_repayment.push({
                                        account_id: entry.account_id,
                                        ref_code: entry.ref_code,
                                        description: entry.description.include?('Pembatalan') ? entry.description : "Pembatalan #{entry.description}",
                                        transaction_type: entry.transaction_type == 'credit' ? :debit : :credit,
                                        amount: entry.amount,
                                        office_id: entry.office_id,
                                        daily_cash_id: entry.daily_cash_id,
                                        document_number: entry.document_number
        })
      end
      journal_revert_repayment
    end

    def journal_revert_hash
      {
        name: @journal.name.include?('Pembatalan') ? @journal.name : "Pembatalan #{@journal.name}",
        description: @journal.description.include?('Pembatalan') ? @journal.description : "Pembatalan #{@journal.description}",
        publish_date: Date.today,
        journal_entries_attributes: journal_entry_revert_repayment_hash
      }
    end

    def execute_revert_repayment
      Journal.new(journal_revert_hash).save
    end
  end
end
