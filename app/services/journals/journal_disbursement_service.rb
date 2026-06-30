module Journals
  class JournalDisbursementService < JournalService
    def initialize(data)
      @journal_data = data[:data]
      @auth ||= Auth::AuthorizeService.new
      @journal_data['office_id'] = @journal_data[:office_id]
      @journal_data[:sge] = @journal_data[:sge].split(//).last(5).join
      transaction_check_type
    end

    def transaction_check_type
      @type_sge = if @journal_data[:transaction_type] == 'electronic'
                    'SGS'
                  else
                    'SGE'
                  end
    end

    def disbursement_hash
      {
        name: "Pencairan #{@type_sge} #{@journal_data[:sge]}",
        description: "Pencairan Uang pinjaman pada tanggal #{Date.today.strftime('%d %b %Y')} #{@type_sge} #{@journal_data[:sge]}",
        publish_date: Date.today,
        transaction_id: @journal_data[:id],
        transaction_type: @journal_data[:transaction_type],
        journal_entries_attributes: disbursement_entries_hash,
        transaction_container_attributes:
          {
            sge: @journal_data[:sge],
            contract_date: @journal_data[:contract_date],
            office_id: @journal_data[:office_id],
            rental_fee: @journal_data[:monthly_fee].to_i,
            loan_amount: @journal_data[:loan_amount].to_i,
            accrual_order: 1,
            transaction_id: @journal_data[:id]
          }
      }
    end

    def disbursement_entries_hash
      [
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_151_000),
          amount: @journal_data[:loan_amount].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Pinjaman #{@type_sge} #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:loan_amount].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pinjaman #{@type_sge} #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:admin_fee].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Admin Pencairan #{@type_sge} #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_121_000),
          amount: @journal_data[:admin_fee].to_i,
          office_id: @journal_data[:office_id],
          transaction_type: :credit,
          description: "Pendapatan Admin Pencairan #{@type_sge} #{@journal_data[:sge]}"
        }
      ]
    end

    def cash_account
      @journal_data[:office_code].nil? ? 1_110_001 : "1110#{@journal_data[:office_code]}".to_i
    end

    def execute
      create_transaction_container
      publish_journal(disbursement_hash)
    end
  end
end
