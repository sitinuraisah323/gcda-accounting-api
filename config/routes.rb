Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  mount ActionCable.server => '/cable'
  namespace :api do
    namespace :v1 do
      get 'accounts/autocomplete' => 'accounts#autocomplete'
      get 'coas/autocomplete' => 'coas#autocomplete'
      get 'branch_office_accounts/autocomplete' => 'branch_office_accounts#autocomplete'
      get 'head_office_accounts/autocomplete' => 'head_office_accounts#autocomplete'
      get 'user/me' => 'user#show'
      get 'budget_request_types/autocomplete' => 'budget_request_types#autocomplete'
      get 'journal_types/autocomplete' => 'journal_types#autocomplete'
      put 'budget_requests/:id/reject' => 'budget_requests#reject_request'
      put 'budget_requests/:id/cancel' => 'budget_requests#cancel_request'
      post 'journals/:type/publish' => 'journals#publish_journal'
      post 'daily_cashes/open_cashier', to: 'daily_cashes#open_cashier'
      post 'daily_cashes/close_cashier', to: 'daily_cashes#close_cashier'
      post 'daily_cashes/transaction', to: 'daily_cashes#post_transaction'
      get 'daily_cashes/today', to: 'daily_cashes#show_today'
      get 'daily_cashes/status', to: 'daily_cashes#cashier_status'
      get 'daily_cashes/opening_balance', to: 'daily_cashes#opening_balance'
      get 'daily_cashes/petty_cash_balance', to: 'daily_cashes#petty_cash_balance'

      get 'ledgers/items', to: 'ledgers#index_ledger_item'
      get 'ledgers/reports', to: 'ledgers#reports'
      get 'ledgers/export_report', to: 'ledgers#export_report'
      get 'ledgers/items/export', to: 'ledgers#export'
      get 'ledgers/items/:id', to: 'ledgers#show_ledger_item'
      
      get 'petty_cash_ledgers/items', to: 'petty_cash_ledgers#index_ledger_item'
      get 'petty_cash_ledgers/items/export', to: 'petty_cash_ledgers#export'
      
      get 'combined_ledgers/items', to: 'combined_ledgers#index_ledger_item'
      get 'combined_ledgers/items/export', to: 'combined_ledgers#export'

      get 'daily_cashes/history_status', to: 'daily_cashes#cashier_history_status'
      get 'cash_books/export', to: 'cash_books#export_cash_book'
      get 'cash_books/print', to: 'cash_books#print_cash_book'
      get 'cash_books/unit_list', to: 'cash_books#list_unit_cashbook'
      post 'cashiers/status', to: 'cashiers#status'
      post 'cashiers/transaction/:type_of_transaction', to: 'cashiers#post_transaction'
      put 'cashiers/approve', to: 'cashiers#approve_open_cashier'
      put 'cashiers/approve/close', to: 'cashiers#approve_close_cashier'
      get 'classifications/autocomplete', to: 'classifications#autocomplete'
      get 'sub_classifications/autocomplete', to: 'sub_classifications#autocomplete'
      get 'sub_classifications/autocomplete/account', to: 'sub_classifications#autocomplete_for_account'
      get 'dashboards/', to: 'dashboards#show'
      get 'petty_cashes/autocomplete', to: 'petty_cashes#autocomplete'
      get 'journals/autocomplete', to: 'journals#autocomplete'
      get 'working_capitals/status', to: 'working_capitals#status'
      get 'working_capitals/approvals', to: 'working_capitals#approval_index'
      get 'working_capitals/approvals/:id', to: 'working_capitals#approval_show'
      get 'working_capitals/histories', to: 'working_capitals#history_index'
      get 'working_capitals/export_history', to: 'working_capitals#export_history'
      get 'widgets/balance', to: 'widgets#cash_balance'
      get 'journals/export', to: 'journals#export'
      get 'chart_of_accounts/autocomplete', to: 'chart_of_accounts#autocomplete'
      get 'working_capitals/history', to: 'working_capital_statements#index'
      get 'working_capitals/statement/:id', to: 'working_capital_statements#show'
      get 'accruals/', to: 'accruals#index_ledger_item'
      get 'accruals/export', to: 'accruals#export'
      put 'cashiers/:office_id/force_open', to: 'cashiers#force_open'
      post 'accounts/array', to: 'accounts#create_array'
      post 'journals/revert', to: 'journals#revert_journal'
      post 'journals/revert_repayment', to: 'journals#revert_journal_repayment'
      get 'non_transactionals/autocomplete', to: 'non_transactionals#autocomplete'
      get 'non_transactionals/coa', to: 'non_transactionals#get_non_transactionals'
      get 'non_transactional_transactions/export', to: 'non_transactional_transactions#export_non_transactional'

      resources :non_transactional_transactions do
        member do
          put '/approve', to: 'non_transactional_transactions#approve'
          put '/reject', to: 'non_transactional_transactions#reject'
          get '/download', to: 'non_transactional_transactions#non_transactional_download_attachment'
        end
      end
      resources :chart_of_accounts
      resources :transaction_reports, only: [:index]
      resources :coas, :non_transactionals
      resources :petty_cashes, only: [:create, :index]
      resources :reports
      resources :budget_requests
      resources :budget_request_types
      resources :budget_request_approvals, only: [:index, :update]
      resources :approval_rules
      resources :branch_office_accounts
      resources :head_office_accounts
      resources :head_account_transactions
      resources :branch_account_transactions
      resources :journals, only: [:index, :show, :create]
      resources :journal_types, :classifications
      resources :daily_cashes, only: :index
      resources :sub_classifications, :accounts, except: :update
      resources :revenues, only: [:index, :show] do
        collection do
          get :categories
        end
      end
      resources :outcomes, only: [:index, :show] do
        collection do
          get :categories
        end
      end
      resources :working_capitals, except: :index do
        member do
          put '/publish', to: 'working_capitals#publish'
          put '/approve', to: 'working_capitals#approve'
          put '/reject', to: 'working_capitals#reject'
          put '/statement/publish', to: 'working_capital_statements#publish_from_head'
          put '/statement/publish_to_unit', to: 'working_capital_statements#publish_from_unit'
          put '/statement/unit_confirmation', to: 'working_capital_statements#sender_confirmation'
          put '/statement/receive', to: 'working_capital_statements#receive'
        end
      end
      resource :sispus do
        member do
          get 'dashboards', to: 'sispus_dashboards#index'
          get 'export_dashboards', to: 'sispus_dashboards#export_dashboards'
        end
      end
    end
  end
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
