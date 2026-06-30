class WorkingCapitalSerializer < ActiveModel::Serializer
  attributes :id, :capital_type, :code, :requested_office_id, :requested_office_name, :status, :amount, :attachment, :date
  has_many :working_capital_approvals
  def date
    object.created_at.to_date.strftime('%d %b %Y')
  end
end
