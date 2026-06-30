module Journals
  class JournalInstallmentPaymentService < JournalService
    def initialize(data)
      @journal_data = data[:data]
      @auth ||= Auth::AuthorizeService.new
      @journal_data['office_id'] = @journal_data[:office_id]
      @journal_data[:sge] = @journal_data[:sge].split(//).last(5).join
    end

    def installment_payment_hash
      {
        name: "Angsuran SCE #{@journal_data[:sge]}",
        description: "Angsuran pada tanggal #{Date.today.strftime('%d %b %Y')} SCE #{@journal_data[:sge]}",
        publish_date: Date.today,
        transaction_id: @journal_data[:id],
        transaction_type: @journal_data[:transaction_type],
        journal_entries_attributes: installment_payment_entries_hash
      }
    end

    def installment_payment_entries_hash
      [
        # Pada saat Nasabah Angsuran
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:installment_amount].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "UP cicilan SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_151_001),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:installment_amount].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "UP cicilan SCE #{@journal_data[:sge]}"
        },

        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:installment_fee].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan sewa modal cicilan SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_111_000),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:installment_fee].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan sewa modal cicilan SCE #{@journal_data[:sge]}"
        },

        # Pada saat terima denda dari nasabah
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
          office_code: @journal_data[:office_code],
          amount: @journal_data[:fine_amount].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Pendapatan denda cicilan SCE #{@journal_data[:sge]}"
        }
      ]
    end

    def cash_account
      @journal_data[:office_code].nil? ? 1_110_001 : "1110#{@journal_data[:office_code]}".to_i
    end

    def execute
      publish_journal(installment_payment_hash)
    end
  end
end
