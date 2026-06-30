module Journals
  class AccrualService
    def initialize
      @transactions = TransactionContainer.where.not(accrual_order: 0)
    end

    def find_account(number)
      Account.find_by(number: number).try(:id)
    end

    def publish_accrual_journal(data)
      Journal.create(accrual_hash(data))
      data.increment!(:accrual_order)
    end

    def accrual_hash(transaction)
      transaction[:sge] = transaction[:sge].split(//).last(5).join

      {
        name: "Pengakuan Bunga Pinjaman #{transaction[:sge]} Bulan ke #{transaction[:accrual_order]}",
        description: "Pengakuan Bunga Pinjaman #{transaction[:sge]} Bulan ke #{transaction[:accrual_order]} Tanggal akad #{transaction[:contract_date].strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: transaction.try(:office_id),
        journal_entries_attributes: [
          {
            account_id: find_account('1160000'),
            ref_code: transaction.try(:sge),
            amount: check_accrual_amount(transaction),
            office_id: transaction.try(:office_id),
            transaction_type: :debit,
            description: "Pengakuan Pendapatan Sewa Modal #{transaction.try(:sge)}"
          },
          {
            account_id: find_account('4111000'),
            ref_code: transaction.try(:sge),
            amount: check_accrual_amount(transaction),
            office_id: transaction.try(:office_id),
            transaction_type: :credit,
            description: "Pendapatan Jasa Simpan #{transaction.try(:sge)}"
          }
        ]
      }
    end

    def check_accrual_amount(data)
      if Date.today - data[:contract_date].to_date <= 15
        data[:rental_fee] / 2
      else
        data[:rental_fee]
      end
    end

    def repayment_hash
      {
        name: 'Simpan Transaksi Pelunasan',
        description: "SGE #{@data[:payload][:sge]}",
        query_type: :repayment,
        journal_transactions_attributes: [
          check_repayment_category
        ]
      }
    end

    def execute
      @transactions.map { |data| publish_accrual_journal(data) }
    end
  end
end
