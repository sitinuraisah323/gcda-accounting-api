namespace :journals do
  desc 'Update account on journal for due dates'
  task due_dates: :environment do
    Journal.where('description ilike ?', '%SGE saat Jatuh%').each do |j|
      regional_id = j.journal_entries.pluck(:regional_id).uniq.first
      puts "Processing : #{j.name} || #{regional_id} || #{j.office_id}"
      next if regional_id.nil?

      rent_account = Account.where(number: '4111000', regional_id: regional_id).last
      repayment_account = Account.where(number: '1151000', regional_id: regional_id).last

      rent = j.journal_entries.where('description ilike ?', 'Sewa SGE%')
              .where(daily_cash_id: nil).last
      rent.update_columns(account_id: rent_account.id) if rent.present?

      repayment = j.journal_entries.where('description ilike ?', 'Pelunasan SGE%')
                   .where(daily_cash_id: nil).last
      repayment.update_columns(account_id: repayment_account.id) if repayment.present?
    end
  end
end
