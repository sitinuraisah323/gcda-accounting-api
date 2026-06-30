module Journals
  class CancelJournalDisbursementService < JournalService
    def initialize(data)
      @journal_data = data[:data]
      @journal_data[:sge] = @journal_data[:sge].split(//).last(5).join
    end

    def disbursement_hash
      {
        name: "Pembatalan Pencairan SGE #{@journal_data[:sge]}",
        description: "Pembatalan Pencairan Uang pinjaman pada tanggal #{Date.today.strftime('%d %b %Y')}",
        publish_date: Date.today,
        transaction_id: @journal_data[:id],
        transaction_type: @journal_data[:transaction_type],
        journal_entries_attributes: disbursement_entries_hash
        #         transaction_container_attributes:
        #           {
        #             sge: @journal_data[:sge],
        #             contract_date: @journal_data[:contract_date],
        #             rental_fee: @journal_data[:monthly_fee].to_i,
        #             loan_amount: @journal_data[:loan_amount].to_i,
        #             accrual_order: 0,
        #             transaction_id: @journal_data[:id]
        #           }
      }
    end

    def disbursement_entries_hash
      [
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_140_000_101),
          amount: @journal_data[:loan_amount].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: ''
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_110_000_201),
          amount: @journal_data[:loan_amount].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: @journal_data[:description]
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_110_000_201),
          amount: @journal_data[:admin_fee].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Admin Pencairan #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_120_000_101),
          amount: @journal_data[:admin_fee].to_i,
          office_id: @journal_data[:office_id],
          transaction_type: :debit,
          description: ''
        }
      ]
    end

    def execute
      TransactionContainer.where(transaction_id: @journal_data[:id]).first.update_column(:accrual_order, '0')
      publish_journal(disbursement_hash)
    end
  end
end
