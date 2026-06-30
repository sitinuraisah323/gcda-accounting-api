namespace :journal_entries do
  desc 'assign office information'
  task assign_office: :environment do
    JournalEntry.where(office_name: nil).each do |je|
      info = JournalEntries::OfficeInformationService.new(office_id: je.office_id).perform
      next if info.nil?

      je.update_columns(info)
      puts "#{je.id} #{je.office_name} #{je.description}"
    end
  end
end
