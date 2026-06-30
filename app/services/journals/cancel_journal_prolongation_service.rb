module Journals
  class CancelJournalProlongationService < JournalService
    def initialize(data)
      @journal_data = data[:data]
    end

    def net_last_amount
      @journal_data['payment_amount'].to_i - (@journal_data['past_loan_amount'].to_i - @journal_data['loan_amount'].to_i + @journal_data['admin_fee'].to_i)
    end

    def check_profit_income
      net_last_amount % @journal_data['monthly_fee'].to_i
    end

    def check_accrual_income
      net_last_amount - check_profit_income
    end

    def repayment_description
      repayment_category ? 'saat' : 'tidak saat'
    end

    def repayment_category
      @journal_data['due_date'].to_date == Date.today
    end

    def prolongation_hash
      {
        name: "Pembatalan Perpanjangan Pinjaman #{@journal_data['sge']}",
        description: "Pembatalan Perpanjangan pinjaman #{repayment_description} Jatuh Tempo tanggal #{Date.today.strftime('%d %b %Y')}",
        publish_date: Date.today,
        transaction_id: @journal_data['id'],
        transaction_type: @journal_data['transaction_type'],
        #         transaction_container_attributes:
        #           {
        #             sge: @journal_data[:sge],
        #             contract_date: Date.today,
        #             rental_fee: @journal_data[:monthly_fee].to_i,
        #             loan_amount: @journal_data[:loan_amount].to_i,
        #             accrual_order: 1,
        #             transaction_id: @journal_data[:id]
        #           },
        journal_entries_attributes: (repayment_category ? due_date_entries : non_due_date_entries) + disbursement_entries_hash
      }
    end

    def due_date_entries
      [
        {
          account_id: find_account(1_110_000_201),
          amount: @journal_data['past_loan_amount'].to_i,
          transaction_type: :credit,
          description: "Pembatalan Pengembalian Pinjaman #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_110_000_201),
          amount: check_profit_income,
          transaction_type: :credit,
          description: "Pembatalan Biaya Sewa #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_140_000_101),
          amount: @journal_data['past_loan_amount'].to_i,
          transaction_type: :debit,
          description: '',
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_190_000_101),
          amount: check_accrual_income,
          transaction_type: :debit,
          description: '',
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        }
      ]
    end

    def non_due_date_entries
      [
        {
          account_id: find_account(1_110_000_201),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :credit,
          description: "Pembatalan Pengembalian Pinjaman #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_110_000_201),
          amount: check_profit_income + check_accrual_income,
          transaction_type: :credit,
          description: "Pembatalan Biaya Sewa #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_140_000_101),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :debit,
          description: '',
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_190_000_101),
          amount: check_accrual_income,
          transaction_type: :debit,
          description: '',
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(4_110_000_101),
          amount: check_profit_income,
          transaction_type: :debit,
          description: '',
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        }
      ]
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
          description: "Pembatalan Pencairan SGE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_110_000_201),
          amount: @journal_data[:admin_fee].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pembatalan Biaya Admin Pencairan #{@journal_data[:sge]}"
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
      publish_journal(prolongation_hash)
    end
  end
end
