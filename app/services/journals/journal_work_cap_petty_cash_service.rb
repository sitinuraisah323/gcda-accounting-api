module Journals
  class JournalWorkCapPettyCashService
    def initialize(work_cap:, current_user:)
      @work_cap = work_cap
      @current_user = current_user
      @amount = work_cap.amount.to_i
    end

    def journal_from_operational
      {
        name: "Penerimaan Petty Cash dari Kas Operasional Unit",
        description: "Penerimaan Petty Cash dari Kas Operasional Unit tanggal #{@work_cap.created_at.strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: @work_cap.requested_office_id,
        journal_entries_attributes: [
          {
            account_id: find_account(cash_account),
            office_code: @current_user.office_code,
            amount: @amount,
            transaction_type: :credit,
            description: "Pengeluaran kas untuk petty cash unit",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          },
          {
            account_id: find_account(1_139_003),
            amount: @amount,
            transaction_type: :debit,
            description: "Ayat silang - Antar Kas",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          },
          {
            account_id: find_account(1_139_003),
            amount: @amount,
            transaction_type: :credit,
            description: "Ayat silang - Antar Kas",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          },
          {
            account_id: find_account(petty_cash_account),
            office_code: @current_user.office_code,
            amount: @amount,
            transaction_type: :debit,
            description: "Penerimaan petty cash dari kas operasional unit",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          }
        ]
      }
    end

    def journal_from_bank
      {
        name: "Penerimaan Petty Cash dari Bank HO",
        description: "Penerimaan Petty Cash dari Bank HO tanggal #{@work_cap.created_at.strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: @work_cap.requested_office_id,
        journal_entries_attributes: [
          {
            account_id: find_account(petty_cash_account),
            office_code: @current_user.office_code,
            amount: @amount,
            transaction_type: :debit,
            description: "Penerimaan petty cash dari bank HO",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          },
          {
            account_id: find_account(1_139_002),
            amount: @amount,
            transaction_type: :credit,
            description: "Ayat Silang - Kas dan Bank",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          }
        ]
      }
    end

    def find_account(account_number)
      Account.find_by(number: account_number).id
    rescue StandardError
      ''
    end

    def cash_account
      @current_user.office_code.nil? ? '1110001' : "1110#{@current_user.office_code}"
    end

    def petty_cash_account
      @current_user.office_code.nil? ? '1110000000' : "1110000#{@current_user.office_code}"
    end

    def execute
      if @work_cap.cash_from == 'cash_operational'
        Journal.create(journal_from_operational)
      else
        Journal.create(journal_from_bank)
      end
    end
  end
end
