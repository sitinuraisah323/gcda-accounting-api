module Api
  module V1
    # Transaction Report COntroller
    class TransactionReportsController < ApplicationController
      def index
        assigment_index
        assignment_date if params.key?(:start_date) & params[:end_date]
        @transaction_reports = @transaction_reports1 + @transaction_reports2
        @transaction_reports = Kaminari.paginate_array(@transaction_reports).page(params[:page] || 1).per(params[:per_page] || 10)
        response_index(@transaction_reports, @transaction_reports)
      end

      def assigment_index
        @transaction_reports1 = BranchAccountTransaction.where(branch_sender_id: current_user.office_id)
                                                        .or(BranchAccountTransaction.where(branch_receiver_id: current_user.office_id))
        @transaction_reports2 = BudgetRequest.where(branch_office_id: current_user.office_id)
      end

      def assignment_date
        start_date = params[:start_date]
        end_date = params[:end_date]
        @transaction_reports1 = @transaction_reports1.where(created_at: start_date..end_date)
        @transaction_reports2 = @transaction_reports2.where(request_date: start_date..end_date)
      end
    end
  end
end
