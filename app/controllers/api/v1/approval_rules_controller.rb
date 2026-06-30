module Api
  module V1
    # COA Controller
    class ApprovalRulesController < ApplicationController
      before_action :set_approval_rule, only: [:show, :update, :destroy]

      def index
        @approval_rules = ApprovalRule.page(params[:page] || 1).per(params[:per_page] || 10)
                                      .order("#{params[:order_by] || 'created_at'} #{params[:order] || 'desc'}")
        @approval_rules = if params[:search]
                            @approval_rules.search(params[:search])
                          else
                            @approval_rules
                          end
        serial_approval_rules = @approval_rules.map { |approval_rules| ApprovalRuleSerializer.new(approval_rules, root: false) }
        response_index(@approval_rules, serial_approval_rules)
      rescue StandardError
        response_bad('Ada Kesalahan Sistem Silahkan Hubungi Admin')
      end

      def autocomplete
        @approval_rule = ApprovalRule.search(params[:query])
                                     .order(name: :asc)
                                     .limit(10)
        response_success(@approval_rule, 'Data Ditemukan')
      end

      # GET /approval_rule/1
      def show
        @approval_rule = ApprovalRuleSerializer.new(@approval_rule)
        response_success(@approval_rule, 'Data Ditemukan')
      end

      # POST /approval_rule
      def create
        @approval_rule = ApprovalRule.new(approval_rule_params.merge(created_by_id: current_user.id))
        @approval_rule_serial = ApprovalRuleSerializer.new(@approval_rule)

        if @approval_rule.save
          response_created(@approval_rule_serial, 'Approval Rule Kota Tersimpan')
        else
          response_error(@approval_rule, 'Data Approval Rule Gagal Tersimpan')
        end
      end

      # PATCH/PUT /approval_rule/1
      def update
        if @approval_rule.update(approval_rule_params.merge(updated_by_id: current_user.id))
          response_updated(@approval_rule, 'Data Approval Rule Terupdate')
        else
          response_error(@approval_rule, 'Data Approval Rule Gagal Terupdate')
        end
      end

      # DELETE /approval_rule/1
      def destroy
        return unless @approval_rule.destroy

        response_ok('Data approval_rule Terhapus')
        @approval_rule.update(deleted_by_id: current_user.id)
      end

      private

      # Use callbacks to share common setup or constraints between actions.
      def set_approval_rule
        @approval_rule = ApprovalRule.find(params[:id])
      rescue StandardError
        response_not_found('Data Tidak Ditemukan')
      end

      # Only allow a trusted parameter "white list" through.
      def approval_rule_params
        params.require(:approval_rule).permit(:user_id, :user_name, :branch_office_id, :branch_office_name, :role)
      end
    end
  end
end
