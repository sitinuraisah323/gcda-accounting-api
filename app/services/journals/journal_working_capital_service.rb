module Journals
  class JournalWorkingCapitalService
    def initialize(work_cap:, amount:, current_user:)
      @work_cap = work_cap
      @amount = amount.to_i
      @current_user = current_user
      @mutation ||= work_cap.working_capital_mutation
    end

    def find_account(account_number)
      Account.find_by(number: account_number).id
    rescue StandardError
      ''
    end

    def journal_receive_hash
      {
        name: "Penerimaan Kas dari Modal Kerja dari #{@mutation.try(:sender_office_name)}",
        description: "Penerimaan Kas dari Modal Kerja tanggal #{@work_cap.created_at.strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: @work_cap.requested_office_id,
        journal_entries_attributes: [
          {
            account_id: find_account(cash_account),
            office_code: @current_user.office_code,
            amount: @amount,
            transaction_type: :debit,
            description: "Penerimaan Kas dari Modal Kerja dari #{@mutation.try(:sender_office_name)}",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          },
          {
            account_id: find_account(check_transfer_method),
            amount: @amount,
            transaction_type: :credit,
            description: "Penerimaan Kas dari Modal Kerja dari #{@mutation.try(:sender_office_name)}",
            ref_code: @work_cap.code,
            office_id: @work_cap.requested_office_id
          }
        ]
      }
    end

    def journal_send_hash
      {
        name: "Pengiriman Modal Kerja ke #{@mutation.try(:receiving_office_name)}",
        description: "Pengiriman Modal Kerja tanggal #{@work_cap.created_at.strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: @mutation.sender_office_id,
        journal_entries_attributes: [
          {
            account_id: find_account("1110#{@mutation.sender_office_code}"),
            amount: @amount,
            office_code: @mutation.sender_office_code,
            transaction_type: :credit,
            description: "Pengiriman Modal Kerja ke #{@mutation.try(:receiving_office_name)}",
            ref_code: @work_cap.code,
            office_id: @mutation.sender_office_id
          },
          {
            account_id: find_account(check_transfer_method),
            amount: @amount,
            transaction_type: :debit,
            description: "Pengiriman Modal Kerja ke #{@mutation.try(:receiving_office_name)}",
            ref_code: @work_cap.code,
            office_id: @mutation.sender_office_id
          }
        ]
      }
    end

    def check_transfer_method
      raise StandardError, 'Error Mutasi Kosong' if @mutation.nil?

      if @mutation.mutation_type == 'head_to_unit' || @mutation.transfer_method == 'bank'
        1_139_002
      else
        1_139_003
      end
    end

    def cash_account
      @current_user.office_code.nil? ? '1110001' : "1110#{@current_user.office_code}"
    end

    def execute
      raise StandardError, 'Error Mutasi Kosong' if @mutation.nil?

      if @mutation.mutation_type == 'head_to_unit'
        raise StandardError, 'Jurnal Gagal Dibuat' unless Journal.create(journal_receive_hash)
      else
        raise StandardError, 'Jurnal Gagal Dibuat' unless Journal.create(journal_send_hash)
        raise StandardError, 'Jurnal Gagal Dibuat' unless Journal.create(journal_receive_hash)
      end
    end
  end
end
