module Journals
  # Journal Service
  class JournalUpdateDateService
    def initialize(journal_id:, date:)
      @journal = Journal.find(journal_id)
      @set_date = date.to_date
    end

    def execute
      created_at_count = (@set_date - @journal.created_at.to_date).day.to_i / 1.day.to_i
      publish_count = (@set_date - @journal.publish_date).day.to_i / 1.day.to_i
      @journal.update_columns(created_at: @journal.created_at + created_at_count.day, publish_date: @journal.publish_date + publish_count.day)

      @journal.journal_entries.each do |journal_entry|
        created_at_count = (@set_date - journal_entry.created_at.to_date).day.to_i / 1.day.to_i
        journal_entry.update_columns(created_at: journal_entry.created_at + created_at_count.day)
      end
    end
  end
end
