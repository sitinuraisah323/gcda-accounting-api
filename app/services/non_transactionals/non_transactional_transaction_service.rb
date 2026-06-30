module NonTransactionals
  # Non Transactional Service
  class NonTransactionalTransactionService
    def initialize(expense: nil, expenses: [], current_user: nil)
      @expense = expense
      @expenses = expenses
      @current_user = current_user

      expense_added_attribute unless expense.nil?
    end

    def expense_added_attribute
      @expense_type = @expense.try(:non_transactional)
      @office_id = @expense.try(:office_id)
      @office = Helpers::CodeSetterService.new @office_id
      @regional_code = @office.call_region_code
      @accounts = Account.where(code: @regional_code)
      @region_id = @office.call_region_id['$oid'] || @office.call_region_id
      @expense_item = @expense_type.non_transactional_items.find_by_region_id(@region_id)
    end

    def select_cash
      if @expense_type.cash_type == 'operational_cash'
        "1110#{@office.call_office_code || 0o00}"
      else
        "1110000#{@office.call_office_code || 0o00}"
      end
    end

    def account_getter(number)
      account = @accounts.find_by_number(number)
      raise StandardError, "Error Akun #{number} pada regional id #{@region_id} regional code #{@regional_code}  Belum Tersedia" unless account.present?

      account.id
    end

    def entry_hash
      {
        name: "#{@expense_type.try(:name)} - #{Date.today.strftime('%d %b %Y')}",
        description: "#{@expense_type.try(:description)} pada tanggal #{Date.today.strftime('%d %b %Y')}",
        publish_date: Date.today,
        office_id: @office_id,
        journal_entries_attributes: [
          {
            ref_code: "#{@expense_type.try(:code)}-#{Date.today}",
            account_id: account_getter(select_cash),
            amount: @expense.try(:amount).to_i,
            transaction_type: @expense_type.try(:transaction_type),
            document_number: @expense.try(:document_number),
            office_id: @office_id,
            description: "#{@expense_type.try(:name)} - #{Date.today.strftime('%d %b %Y')}",
            unit_description: @expense.description
          },
          {
            ref_code: "#{@expense_type.try(:code)}-#{Date.today}",
            account_id: @expense_item.try(:account_id),
            amount: @expense.try(:amount).to_i,
            transaction_type: @expense_type.try(:transaction_type) == 'debit' ? 'credit' : 'debit',
            office_id: @office_id,
            document_number: @expense.try(:document_number),
            description: "#{@expense_type.try(:name)} - #{Date.today.strftime('%d %b %Y')}",
            unit_description: @expense.description
          }
        ]
      }
    end

    def publish_journals
      entry = Journal.new entry_hash
      entry.save
    end

    def set_non_transactional_transactions
      office_type = @current_user.office_type == 'unit' ? 'office_id' : "#{@current_user.office_type}_id"

      @expenses = if @current_user.office_type == 'head'
                    @expenses
                  else
                    @expenses.where("#{office_type} = ?", @current_user.office_id)
                  end
    end
  end
end
