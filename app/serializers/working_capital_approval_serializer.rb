class WorkingCapitalApprovalSerializer < ActiveModel::Serializer
  attributes :id, :approval_status, :office_id, :office_type, :office_name, :cash_balance

  def cash_balance
    DailyCash.where(office_id: object.try(:working_capital).try(:requested_office_id)).last.try(:remaining_balance)
  end
end
