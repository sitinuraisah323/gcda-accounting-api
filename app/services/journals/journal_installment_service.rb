module Journals
  class JournalInstallmentService < JournalService
    def initialize(data)
      @journal_data = data[:data]
      @auth ||= Auth::AuthorizeService.new
      @journal_data['office_id'] = @journal_data[:office_id]
      @journal_data[:sge] = @journal_data[:sge].split(//).last(5).join
    end

    def installment_hash
      {
        name: "Kredit Cicilan SCE #{@journal_data[:sge]}",
        description: "Kredit Cicilan pada tanggal #{Date.today.strftime('%d %b %Y')} SCE #{@journal_data[:sge]}",
        publish_date: Date.today,
        transaction_id: @journal_data[:id],
        transaction_type: @journal_data[:transaction_type],
        journal_entries_attributes: installment_entries_hash,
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

    def installment_entries_hash
      [
        # Pada Saat Pembelian Emas ke HRTA
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_120_000),
          amount: @journal_data[:total_buy_price].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Setara kas LM (harga pembelian) SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:total_buy_price].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Setara kas LM (harga pembelian) SCE #{@journal_data[:sge]}"
        },

        # Pada Saat Nasabah Membayar DP (Uang Muka)
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:down_payment].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Setara kas LM (pembayaran DP) SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_120_000),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:down_payment].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Setara kas LM (pembayaran DP) SCE #{@journal_data[:sge]}"
        },

        # Pada saat pengakuan Piutang
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_151_001),
          amount: @journal_data[:total_buy_price].to_i - @journal_data[:down_payment].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "UP cicilan SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:total_buy_price].to_i - @journal_data[:down_payment].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "UP cicilan SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:total_buy_price].to_i - @journal_data[:down_payment].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Setara kas LM (uang pinjaman) SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(1_120_000),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:total_buy_price].to_i - @journal_data[:down_payment].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Setara kas LM (uang pinjaman) SCE #{@journal_data[:sge]}"
        },

        # Jasa Layanan
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(cash_account),
          amount: @journal_data[:admin_fee].to_i,
          transaction_type: :debit,
          office_id: @journal_data[:office_id],
          description: "Jasa Layanan SCE #{@journal_data[:sge]}"
        },
        {
          ref_code: @journal_data[:sge],
          account_id: find_account(4_124_000),
          office_code: @journal_data[:office_code],
          amount: @journal_data[:admin_fee].to_i,
          transaction_type: :credit,
          office_id: @journal_data[:office_id],
          description: "Jasa Layanan SCE #{@journal_data[:sge]}"
        }
      ]
    end

    def cash_account
      @journal_data[:office_code].nil? ? 1_110_001 : "1110#{@journal_data[:office_code]}".to_i
    end

    def execute
      create_transaction_container
      publish_journal(installment_hash)
    end
  end
end
