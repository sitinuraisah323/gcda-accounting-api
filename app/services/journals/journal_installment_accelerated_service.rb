module Journals
  class JournalInstallmentAcceleratedService < JournalService
    def initialize(data)
      @journal_data = data
      @auth ||= Auth::AuthorizeService.new
      @journal_data[:sge] = @journal_data[:sge].split(//).last(5).join
    end

    def journal_hash
      {
        name: "Pelunsan Dipercepat SCE #{@journal_data[:sge]}",
        description: "Pelunasan dipercepat pada tanggal #{Date.today.strftime('%d %b %Y')} SCE #{@journal_data[:sge]}",
        publish_date: Date.today,
        transaction_id: @journal_data[:id],
        transaction_type: @journal_data[:transaction_type],
        journal_entries_attributes: journal_entries_hash
      }
    end

    def journal_entries_hash
      [
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:remaining_loan].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Piutang usaha - cicilan emas SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_151_001),
          amount: @journal_data[:remaining_loan].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Piutang usaha - cicilan emas SCE #{@journal_data[:sge]}"
        },

        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:installment_fee].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan sewa modal usaha SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_111_000),
          amount: @journal_data[:installment_fee].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan sewa modal usaha SCE #{@journal_data[:sge]}"
        },

        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:fine_amount].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan denda cicilan SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_122_000),
          amount: @journal_data[:fine_amount].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan denda cicilan SCE #{@journal_data[:sge]}"
        },

        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:penalty].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan operasinal lainnya SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_123_000),
          amount: @journal_data[:penalty].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan operasinal lainnya SCE #{@journal_data[:sge]}"
        }
      ]
    end

    def cash_account
      @journal_data[:office_code].nil? ? 1_110_001 : "1110#{@journal_data[:office_code]}".to_i
    end

    def execute
      publish_journal(journal_hash)
    end
  end
end
