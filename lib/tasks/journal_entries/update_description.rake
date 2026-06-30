namespace :journal_entries do
  desc 'update description for repayment'
  task update_description: :environment do
    JournalEntry.where('description ilike ?', 'Pengembalian Pinjaman %').each do |je|
      sge_number = je.description.split(' ')[-1]
      sort_sge_number = sge_number.split('-')[-1]
      je.update_columns(description: "Pelunasan SGE #{sort_sge_number}")
    end
  end
end
