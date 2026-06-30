namespace :accrual do
  desc 'schedule menambahkan container tanggal baru setiap hari'
  task create: :environment do
    Journals::AccrualService.new.execute
  end
end
