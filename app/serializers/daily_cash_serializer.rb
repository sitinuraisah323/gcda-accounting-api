class DailyCashSerializer < ActiveModel::Serializer
  attributes :id, :opening_time, :is_closing_approved, :opening_balance, :cashier_name, :office_name, :remaining_balance,
             :daily_cash_reports, :status, :cash_report_items, :closing_report, :cashier_status, :closing_time,
             :opening_petty_cash, :remaining_petty_cash, :petty_cash_reports
  def cash_report_items
    object.cash_report_items.map do |item|
      {
        nominal: item.nominal,
        quantity: item.quantity,
        total: item.nominal * item.quantity,
        money_type: item.money_type
      }
    end
  end

  def closing_time
    object.try(:closing_report).try(:created_at)
  end

  def is_closing_approved
    is_approve = object.try(:closing_report).try(:is_approve)
    case is_approve
    when true
      true
    when false
      false
    else
      'cashier_still_open'
    end
  end

  def daily_cash_reports
    object.ledger_items.map do |var|
      {
        initial_balance: var.initial_balance,
        after_balance: var.after_balance,
        balance: var.balance,
        balance_type: var.balance_type,
        ref: var.ref
      }
    end
  end

  def closing_report
    {
      closing_time: object.try(:closing_report).try(:closing_time),
      closing_balance: object.try(:closing_report).try(:closing_balance),
      cash_report_items: object.try(:closing_report).try(:cash_report_items)
    }
  end

  def opening_petty_cash
    return 0 unless object.petty_cash.present?
    object.petty_cash.opening_balance
  end

  def remaining_petty_cash
    return 0 unless object.petty_cash.present?
    object.petty_cash.remaining_balance
  end

  def petty_cash_reports
    return [] unless object.petty_cash.present?
    object.try(:petty_cash).try(:petty_cash_reports).map do |item|
      {
        nominal: item.nominal,
        quantity: item.quantity,
        total: item.nominal * item.quantity,
        money_type: item.money_type,
        type: item.type
      }
    end
  end
end
