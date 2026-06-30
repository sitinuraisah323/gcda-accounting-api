# Approval Index
class WorkCapIndexApprovalSerializer < ActiveModel::Serializer
  attributes :id, :capital_type, :code, :requested_office_id, :requested_office_name, :amount,
             :unit_approval, :branch_approval, :region_approval, :head_approval,
             :unit_name, :branch_name, :regional_name,
             :sender_office_name,
             :attachment, :date, :is_ready, :cash_balance,
             :status, :button_status, :mutation_type, :created_at, :updated_at

  def button_status
    if object.try(:status) == 'waiting_approval' && find_approval_status(object.try(:office_type)) == 'waiting'
      'approval'
    elsif find_approval_status(object.try(:office_type)) == 'approved' && object.status == 'waiting_approval'
      'mutation'
    end
  end

  def cash_balance
    DailyCash.where(office_id: object.requested_office_id).last.try(:remaining_balance)
  end

  def unit_approval
    find_approval_status('unit')
  end

  def branch_approval
    find_approval_status('branch')
  end

  def unit_name
    branch = object.working_capital_approvals.where(office_type: 'unit').last
    branch.try(:office_name)
  end

  def branch_name
    branch = object.working_capital_approvals.where(office_type: 'branch').last
    branch.try(:office_name)
  end

  def regional_name
    regional = object.working_capital_approvals.where(office_type: 'region').last
    regional.try(:office_name)
  end

  def sender_office_name
    return if object.working_capital_mutation.nil?

    object.working_capital_mutation.try(:sender_office_name)
  end

  def region_approval
    find_approval_status('region')
  end

  def head_approval
    find_approval_status('head')
  end

  def find_approval_status(type)
    object.working_capital_approvals.find_by(office_type: type).try(:approval_status)
  end

  def is_ready
    return 'done' if object.status == 'done'
    return true if object.office_type == 'head' && region_approval == 'approved'
    return true if object.office_type == 'region' && branch_approval == 'approved'
    return true if object.office_type == 'branch'

    false
  end

  def date
    object.created_at.to_date.strftime('%d %b %Y')
  end

  def attachment
    object.attachment.url
  end

  def mutation_type
    object.working_capital_mutation.try(:mutation_type)
  end
end
