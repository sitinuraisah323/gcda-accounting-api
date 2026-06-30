module Journals
  class JournalProlongationService < JournalService
    def initialize(data)
      @journal_data = data[:data]
      @journal_data['sge'] = @journal_data['sge'].split(//).last(5).join
      @journal_data['past_sge'] = @journal_data['past_sge'].split(//).last(5).join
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
        name: "Perpanjangan GC #{@journal_data['sge']}",
        description: "Perpanjangan pinjaman #{repayment_description} Jatuh Tempo tanggal #{Date.today.strftime('%d %b %Y')}",
        publish_date: Date.today,
        transaction_id: @journal_data['id'],
        transaction_type: @journal_data['transaction_type'],
        transaction_container_attributes:
          {
            sge: @journal_data['sge'],
            contract_date: Date.today,
            rental_fee: @journal_data['monthly_fee'].to_i,
            office_id: @journal_data['office_id'],
            loan_amount: @journal_data['loan_amount'].to_i,
            accrual_order: 1,
            transaction_id: @journal_data['id']
          },
        journal_entries_attributes: (repayment_category ? due_date_entries : non_due_date_entries) + disbursement_entries_hash
      }
    end

    def due_date_entries
      [
        {
          account_id: find_account(cash_account),
          amount: @journal_data['past_loan_amount'].to_i,
          transaction_type: :debit,
          office_code: @journal_data['office_code'],
          description: "Pengembalian SGE #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(cash_account),
          amount: check_profit_income,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Sewa SGE #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_151_000),
          amount: @journal_data['past_loan_amount'].to_i,
          transaction_type: :credit,
          description: '',
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_160_000),
          amount: check_accrual_income,
          transaction_type: :credit,
          description: :credit,
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        }
      ]
    end

    def non_due_date_entries
      [
        {
          account_id: find_account(cash_account),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :debit,
          office_code: @journal_data['office_code'],
          description: "Pengembalian GC #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(cash_account),
          amount: check_profit_income + check_accrual_income,
          transaction_type: :debit,
          office_code: @journal_data['office_code'],
          description: "Sewa #{@journal_data['past_sge']}",
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_151_000),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :credit,
          description: '',
          ref_code: @journal_data['past_sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_160_000),
          amount: check_accrual_income,
          transaction_type: :credit,
          description: :credit,
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(4_111_000),
          amount: check_profit_income,
          transaction_type: :credit,
          description: :credit,
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        }
      ]
    end

    def disbursement_entries_hash
      [
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_151_000),
          amount: @journal_data[:loan_amount].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: ''
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:loan_amount].to_i,
          transaction_type: :credit,
          office_code: @journal_data['office_code'],
          office_id: @journal_data[:office_id],
          description: "Pencairan SGE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:admin_fee].to_i,
          transaction_type: :debit,
          office_code: @journal_data['office_code'],
          office_id: @journal_data[:office_id],
          description: "Admin Pencairan #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_121_000),
          amount: @journal_data[:admin_fee].to_i,
          office_id: @journal_data[:office_id],
          transaction_type: :credit,
          description: ''
        }
      ]
    end

    def cash_account
      @journal_data['office_code'].nil? ? 1_110_001 : "1110#{@journal_data['office_code']}".to_i
    end

    def execute
      create_transaction_container
      transaction = TransactionContainer.find_by(sge: @journal_data['past_sge'])
      transaction.update(accrual_order: 0)
      publish_journal(prolongation_hash)
    end
  end
end
