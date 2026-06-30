namespace :account do
  desc 'Menandai semua akun kas'
  task convert: :environment do
    Accounts::AssignCashService.new.convert_account
  end

  desc 'marking jurnal kas'
  task mark: :environment do
    Accounts::AssignCashService.new.mark_entries
  end
end
