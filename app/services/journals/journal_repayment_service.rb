module Journals
  class JournalRepaymentService < JournalService
    def check_profit_income
      (@journal_data['payment_amount'].to_i - @journal_data['loan_amount'].to_i) % @journal_data['monthly_fee'].to_i
    end

    def check_accrual_income
      @journal_data['payment_amount'].to_i - @journal_data['loan_amount'].to_i - check_profit_income
    end

    def repayment_description
      if @journal_data['due_date'].to_date == Date.today
        'Saat'
      elsif @journal_data['due_date'].to_date <= Date.today
        'Telat'
      else
        'Tidak saat '
      end
    end

    def repayment_category
      if @journal_data['due_date'].to_date == Date.today
        due_date_entries
      elsif @journal_data['due_date'].to_date <= Date.today
        late_date_entries
      else
        non_due_date_entries
      end
    end

    def transaction_check_type
      if @journal_data['product_name'] == 'Gadai Elektronik'
        'SGS'
      else
        'SGE'
      end
    end

    def repayment_hash
      {
        name: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
        description: "Pelunasan #{transaction_check_type} #{repayment_description} Jatuh Tempo tanggal #{Date.today.strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: @journal_data['office_id'],
        transaction_id: @journal_data['id'],
        transaction_type: @journal_data['transaction_type'],
        journal_entries_attributes: repayment_category
      }
    end

    def due_date_entries
      [
        {
          account_id: find_account(cash_account),
          amount: @journal_data['loan_amount'].to_i,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(cash_account),
          amount: check_accrual_income + check_profit_income,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Sewa #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_151_000),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :credit,
          description: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(4_111_000),
          amount: check_accrual_income + check_profit_income,
          transaction_type: :credit,
          description: "Sewa #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        }
      ]
    end

    def late_date_entries
      [
        {
          account_id: find_account(cash_account),
          amount: @journal_data['loan_amount'].to_i,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(cash_account),
          amount: @journal_data['payment_detail']['rental_amount'].to_i,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Sewa #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(cash_account),
          amount: @journal_data['payment_detail']['fine_amount'].to_i,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Denda #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_151_000),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :credit,
          description: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_160_000),
          amount: @journal_data['payment_detail']['rental_amount'].to_i,
          transaction_type: :credit,
          description: "Sewa #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(4_122_000),
          amount: @journal_data['payment_detail']['fine_amount'].to_i,
          transaction_type: :credit,
          description: "Denda #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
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
          description: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(cash_account),
          amount: check_profit_income + check_accrual_income,
          office_code: @journal_data['office_code'],
          transaction_type: :debit,
          description: "Sewa #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_151_000),
          amount: @journal_data['loan_amount'].to_i,
          transaction_type: :credit,
          description: "Pelunasan #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(1_160_000),
          amount: check_accrual_income,
          transaction_type: :credit,
          description: "Pendapatan YMHD #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        },
        {
          account_id: find_account(4_111_000),
          amount: check_profit_income,
          transaction_type: :credit,
          description: "Sewa #{transaction_check_type} #{@journal_data['sge']}",
          ref_code: @journal_data['sge'],
          office_id: @journal_data['office_id']
        }
      ]
    end

    def cash_account
      @journal_data['office_code'].nil? ? 1_110_001 : "1110#{@journal_data['office_code']}".to_i
    end

    def execute
      @journal_data['sge'] = @journal_data['sge'].split(//).last(5).join
      create_transaction_container
      repayment_hash
    end
  end
end
