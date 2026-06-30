class SispusDashboardsSerializer < ActiveModel::Serializer
  attributes :id, :unit, :branch_office_id, :area_id, :region_id, :total_cashbook_credit, :total_cashbook_debit, :accounting, :summary_transaction

  def id
    object[:unit]['id']
  end

  def unit
    object[:unit]['name']
  end

  def area_id
    object[:unit]['area_id']
  end

  def region_id
    object[:unit]['region_id']
  end

  def branch_office_id
    object[:unit]['branch_office_id']
  end

  def total_cashbook_credit
    object[:total_cashbook_credit]
  end

  def total_cashbook_debit
    object[:total_cashbook_debit]
  end

  def accounting
    object[:accounting]
  end

  def summary_transaction
    @percentage_os_dpd = 0
    @total_os = 0
    @total_dpd_os = 0
    if object[:summary_transaction]['data'].present?
      object[:summary_transaction]['data'].map do |data|
        @total_os = data['remaining_installment_os'].to_i + data['regular_total_os'].to_i
        @total_dpd_os = data['total_dpd_os'].to_i + data['total_dpd_installment_os'].to_i
      end
      @percentage_os_dpd = ((@total_dpd_os.to_f / @total_os.to_f) * 100).ceil(2) if @total_os != 0 && @total_dpd_os != 0
      {
        id: object[:summary_transaction]['data'][0]['id'],
        date: object[:summary_transaction]['data'][0]['date'],
        office_id: object[:summary_transaction]['data'][0]['office_id'],
        office_name: object[:summary_transaction]['data'][0]['office_name'],
        regular_total_noa: object[:summary_transaction]['data'][0]['regular_total_noa'],
        regular_total_os: object[:summary_transaction]['data'][0]['regular_total_os'],
        regular_disbursement_noa: object[:summary_transaction]['data'][0]['regular_disbursement_noa'],
        regular_disbursement_os: object[:summary_transaction]['data'][0]['regular_disbursement_os'],
        regular_repayment_noa: object[:summary_transaction]['data'][0]['regular_repayment_noa'],
        regular_repayment_os: object[:summary_transaction]['data'][0]['regular_repayment_os'],
        total_dpd_os: object[:summary_transaction]['data'][0]['total_dpd_os'].to_i,
        total_dpd_noa: object[:summary_transaction]['data'][0]['total_dpd_noa'],
        remaining_installment_noa: object[:summary_transaction]['data'][0]['remaining_installment_noa'],
        remaining_installment_os: object[:summary_transaction]['data'][0]['remaining_installment_os'].to_i,
        total_dpd_installment_noa: object[:summary_transaction]['data'][0]['total_dpd_installment_noa'],
        total_dpd_installment_os: object[:summary_transaction]['data'][0]['total_dpd_installment_os'].to_i,
        percentage_os_dpd: @percentage_os_dpd
      }
    else
      {
        id: nil,
        date: nil,
        office_id: nil,
        office_name: nil,
        regular_total_noa: 0,
        regular_total_os: 0,
        regular_disbursement_noa: 0,
        regular_disbursement_os: 0,
        regular_repayment_noa: 0,
        regular_repayment_os: 0,
        total_dpd_os: 0,
        total_dpd_noa: 0,
        remaining_installment_noa: 0,
        remaining_installment_os: 0,
        total_dpd_installment_noa: 0,
        total_dpd_installment_os: 0,
        percentage_os_dpd: 0
      }
    end
  end
end
