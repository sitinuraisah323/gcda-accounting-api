module Journals
  class JournalCashoutService < JournalService
    def cashout_hash
      {
        name: "Pengeluaran kas ##{@journal_data['cashout_id']}",
        description: "Pengeluaran kas pada tanggal #{Date.today.strftime('%d %b %Y')}, ",
        publish_date: Date.today,
        journal_type_id: JournalType.find_by(prefix: 'CO').id,
        journal_type_name: JournalType.find_by(prefix: 'CO').name,
        journal_entries_attributes: cashout_entries_hash
      }
    end

    def cashout_entries_hash
      [
        {
          account_id: find_account(1_110_201),
          amount: @journal_data['amount'].to_i,
          transaction_type: :debit,
          description: ''
        },
        {
          account_id: find_account(@journal_data['account']),
          amount: @journal_data['amount'].to_i,
          transaction_type: :credit,
          description: @journal_data['description']
        }
      ]
    end

    def execute
      cashout_hash
    end
  end
end
