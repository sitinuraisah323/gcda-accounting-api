# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `rails
# db:schema:load`. When creating a new database, `rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2023_06_28_082247) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "account_transactions", force: :cascade do |t|
    t.bigint "branch_office_account_id"
    t.bigint "head_office_account_id"
    t.boolean "transaction_type"
    t.string "branch_office_id"
    t.string "branch_office_name"
    t.string "head_office_id"
    t.string "head_office_name"
    t.integer "amount"
    t.text "description"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.float "interest_rate"
    t.integer "office_cash"
    t.integer "petty_cash"
    t.integer "unforeseen_expenses"
    t.index ["branch_office_account_id"], name: "index_account_transactions_on_branch_office_account_id"
    t.index ["deleted_at"], name: "index_account_transactions_on_deleted_at"
    t.index ["head_office_account_id"], name: "index_account_transactions_on_head_office_account_id"
  end

  create_table "accounts", force: :cascade do |t|
    t.bigint "account_number"
    t.string "item"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "sub_classification_id"
    t.boolean "locked", default: false
    t.string "name"
    t.string "number"
    t.bigint "category_id"
    t.string "regional_id"
    t.string "code"
    t.boolean "is_cash_account", default: false
    t.index ["category_id"], name: "index_accounts_on_category_id"
    t.index ["deleted_at"], name: "index_accounts_on_deleted_at"
    t.index ["sub_classification_id"], name: "index_accounts_on_sub_classification_id"
  end

  create_table "approval_rules", force: :cascade do |t|
    t.integer "user_id"
    t.string "user_name", null: false
    t.string "branch_office_id"
    t.string "branch_office_name", null: false
    t.integer "role"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["branch_office_id"], name: "index_approval_rules_on_branch_office_id"
    t.index ["deleted_at"], name: "index_approval_rules_on_deleted_at"
    t.index ["user_id"], name: "index_approval_rules_on_user_id"
  end

  create_table "bank_statements", force: :cascade do |t|
    t.bigint "working_capital_id"
    t.string "attachment"
    t.string "description"
    t.date "publish_date"
    t.bigint "amount"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_bank_statements_on_deleted_at"
    t.index ["working_capital_id"], name: "index_bank_statements_on_working_capital_id"
  end

  create_table "branch_account_transactions", force: :cascade do |t|
    t.integer "branch_sender_id", null: false
    t.integer "branch_receiver_id", null: false
    t.integer "branch_account_sender_id", null: false
    t.integer "branch_account_receiver_id", null: false
    t.string "branch_sender_name"
    t.string "branch_receiver_name"
    t.boolean "transaction_type"
    t.integer "amount"
    t.text "description"
    t.integer "office_cash"
    t.integer "petty_cash"
    t.integer "unforeseen_expenses"
    t.float "interest_rate"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_branch_account_transactions_on_deleted_at"
  end

  create_table "branch_office_accounts", force: :cascade do |t|
    t.string "bank_code", null: false
    t.string "bank_name", null: false
    t.string "account_name", null: false
    t.string "account_number", null: false
    t.string "branch_office_id", null: false
    t.string "branch_office_name", null: false
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_branch_office_accounts_on_deleted_at"
  end

  create_table "budget_request_types", force: :cascade do |t|
    t.bigint "coa_id"
    t.string "name"
    t.text "description"
    t.boolean "status", default: true
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["coa_id"], name: "index_budget_request_types_on_coa_id"
    t.index ["deleted_at"], name: "index_budget_request_types_on_deleted_at"
  end

  create_table "budget_requests", force: :cascade do |t|
    t.bigint "budget_request_type_id"
    t.text "description"
    t.string "attachment"
    t.string "branch_office_name", null: false
    t.integer "status", default: 0, null: false
    t.datetime "approved_at"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "branch_office_id"
    t.datetime "request_date"
    t.string "requested_user_id"
    t.string "requested_user_name"
    t.string "approved_by_user_name"
    t.string "approved_by_user_id"
    t.string "code"
    t.text "rejection_reason"
    t.integer "rejected_by_id"
    t.string "rejected_by_name"
    t.bigint "nominal"
    t.index ["budget_request_type_id"], name: "index_budget_requests_on_budget_request_type_id"
    t.index ["deleted_at"], name: "index_budget_requests_on_deleted_at"
  end

  create_table "cash_report_items", force: :cascade do |t|
    t.bigint "daily_cash_id"
    t.bigint "closing_report_id"
    t.integer "nominal"
    t.integer "quantity"
    t.integer "money_type"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["closing_report_id"], name: "index_cash_report_items_on_closing_report_id"
    t.index ["daily_cash_id"], name: "index_cash_report_items_on_daily_cash_id"
    t.index ["deleted_at"], name: "index_cash_report_items_on_deleted_at"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name"
    t.string "number"
    t.text "description"
    t.integer "parent_id"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "is_parent", default: false
    t.boolean "locked", default: false
    t.index ["deleted_at"], name: "index_categories_on_deleted_at"
    t.index ["is_parent"], name: "index_categories_on_is_parent"
    t.index ["locked"], name: "index_categories_on_locked"
    t.index ["parent_id"], name: "index_categories_on_parent_id"
  end

  create_table "classifications", force: :cascade do |t|
    t.string "name"
    t.string "prefix"
    t.integer "prefix_count", default: 1
    t.boolean "locked", default: false
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_classifications_on_deleted_at"
  end

  create_table "closing_reports", force: :cascade do |t|
    t.bigint "daily_cash_id"
    t.datetime "closing_time"
    t.decimal "closing_balance", precision: 15, scale: 3
    t.string "cashier_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "is_approve"
    t.index ["daily_cash_id"], name: "index_closing_reports_on_daily_cash_id"
    t.index ["deleted_at"], name: "index_closing_reports_on_deleted_at"
  end

  create_table "daily_cashes", force: :cascade do |t|
    t.boolean "status"
    t.datetime "opening_time"
    t.date "date_open"
    t.decimal "opening_balance", precision: 15, scale: 3
    t.decimal "remaining_balance", precision: 15, scale: 3
    t.string "cashier_name"
    t.string "office_id"
    t.string "office_name"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "cashier_status", default: false
    t.string "office_code"
    t.string "cashier_id"
    t.index ["date_open", "office_id", "deleted_at"], name: "index_daily_cashes_on_date_open_and_office_id_and_deleted_at", unique: true
    t.index ["deleted_at"], name: "index_daily_cashes_on_deleted_at"
  end

  create_table "dashboards", force: :cascade do |t|
    t.string "office_id"
    t.date "date"
    t.string "month"
    t.decimal "os_income"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "head_office_accounts", force: :cascade do |t|
    t.string "bank_code"
    t.string "bank_name"
    t.string "account_name"
    t.string "account_number"
    t.string "head_office_id"
    t.string "head_office_name"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_head_office_accounts_on_deleted_at"
  end

  create_table "journal_entries", force: :cascade do |t|
    t.bigint "journal_id"
    t.bigint "account_id"
    t.string "ref_code"
    t.text "description"
    t.integer "transaction_type"
    t.bigint "amount"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "office_id"
    t.integer "daily_cash_id"
    t.string "document_number"
    t.boolean "is_cash_entry", default: false
    t.boolean "is_balance_affected", default: false
    t.string "branch_id"
    t.string "branch_name"
    t.string "area_id"
    t.string "area_name"
    t.string "regional_id"
    t.string "regional_name"
    t.string "office_name"
    t.string "unit_description"
    t.integer "cash_type", default: 0
    t.index ["account_id"], name: "index_journal_entries_on_account_id"
    t.index ["deleted_at"], name: "index_journal_entries_on_deleted_at"
    t.index ["journal_id"], name: "index_journal_entries_on_journal_id"
    t.index ["office_id"], name: "index_journal_entries_on_office_id"
    t.index ["transaction_type"], name: "index_journal_entries_on_transaction_type"
  end

  create_table "journal_types", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.string "prefix"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_journal_types_on_deleted_at"
  end

  create_table "journals", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.date "publish_date"
    t.integer "journal_type_id"
    t.string "journal_type_name"
    t.string "office_id"
    t.integer "bank_statement_id"
    t.integer "working_capital_mutation_id"
    t.integer "transaction_id"
    t.string "transaction_type"
    t.index ["deleted_at"], name: "index_journals_on_deleted_at"
  end

  create_table "ledger_items", force: :cascade do |t|
    t.bigint "daily_cash_id"
    t.integer "after_balance"
    t.integer "initial_balance"
    t.integer "balance"
    t.integer "balance_type"
    t.string "ref"
    t.string "description"
    t.string "office_id"
    t.string "office_name"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_ledger_items_on_account_id"
    t.index ["daily_cash_id"], name: "index_ledger_items_on_daily_cash_id"
    t.index ["deleted_at"], name: "index_ledger_items_on_deleted_at"
    t.index ["office_id"], name: "index_ledger_items_on_office_id"
  end

  create_table "non_transactional_items", force: :cascade do |t|
    t.bigint "non_transactional_id"
    t.bigint "account_id"
    t.string "region_id"
    t.string "region_name"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_non_transactional_items_on_account_id"
    t.index ["deleted_at"], name: "index_non_transactional_items_on_deleted_at"
    t.index ["non_transactional_id"], name: "index_non_transactional_items_on_non_transactional_id"
  end

  create_table "non_transactional_transactions", force: :cascade do |t|
    t.string "description"
    t.string "document_number"
    t.bigint "non_transactional_id"
    t.string "number"
    t.bigint "amount"
    t.string "office_id"
    t.string "office_name"
    t.string "branch_id"
    t.string "area_id"
    t.string "region_id"
    t.datetime "publish_time"
    t.integer "status"
    t.string "attachment"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "cash_type", default: 0
    t.index ["deleted_at"], name: "index_non_transactional_transactions_on_deleted_at"
    t.index ["non_transactional_id"], name: "index_non_transactional_transactions_on_non_transactional_id"
  end

  create_table "non_transactionals", force: :cascade do |t|
    t.string "name"
    t.string "code"
    t.text "description"
    t.integer "transaction_type"
    t.integer "cash_type"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_non_transactionals_on_deleted_at"
  end

  create_table "petty_cash_reports", force: :cascade do |t|
    t.bigint "petty_cash_id"
    t.integer "type"
    t.integer "nominal"
    t.integer "quantity"
    t.integer "money_type"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_petty_cash_reports_on_deleted_at"
    t.index ["petty_cash_id"], name: "index_petty_cash_reports_on_petty_cash_id"
  end

  create_table "petty_cashes", force: :cascade do |t|
    t.bigint "daily_cash_id"
    t.datetime "opening_time"
    t.date "date_open"
    t.integer "opening_balance"
    t.integer "remaining_balance"
    t.integer "closing_balance"
    t.string "cashier_name"
    t.string "office_id"
    t.string "office_name"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "cashier_id"
    t.index ["daily_cash_id"], name: "index_petty_cashes_on_daily_cash_id"
    t.index ["deleted_at"], name: "index_petty_cashes_on_deleted_at"
  end

  create_table "reports", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["deleted_at"], name: "index_reports_on_deleted_at"
  end

  create_table "sub_classification_hierarchies", id: false, force: :cascade do |t|
    t.integer "ancestor_id", null: false
    t.integer "descendant_id", null: false
    t.integer "generations", null: false
    t.index ["ancestor_id", "descendant_id", "generations"], name: "sub_classification_anc_desc_idx", unique: true
    t.index ["descendant_id"], name: "sub_classification_desc_idx"
  end

  create_table "sub_classifications", force: :cascade do |t|
    t.string "name"
    t.bigint "classification_id"
    t.integer "account_prefix_count", default: 0
    t.string "prefix"
    t.integer "prefix_count", default: 1
    t.integer "parent_id"
    t.boolean "locked", default: false
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["classification_id"], name: "index_sub_classifications_on_classification_id"
    t.index ["deleted_at"], name: "index_sub_classifications_on_deleted_at"
  end

  create_table "transaction_containers", force: :cascade do |t|
    t.integer "transaction_id"
    t.date "contract_date"
    t.integer "rental_fee"
    t.bigint "loan_amount"
    t.string "sge"
    t.integer "accrual_order"
    t.bigint "journal_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "office_id"
    t.index ["journal_id"], name: "index_transaction_containers_on_journal_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "working_capital_approvals", force: :cascade do |t|
    t.bigint "working_capital_id"
    t.string "office_id"
    t.integer "office_type"
    t.integer "approval_status"
    t.string "rejected_reason"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.datetime "deleted_at"
    t.string "office_name"
    t.index ["deleted_at"], name: "index_working_capital_approvals_on_deleted_at"
    t.index ["office_type", "working_capital_id", "deleted_at"], name: "index_working_capital_approvals_office_uniq", unique: true
    t.index ["working_capital_id"], name: "index_working_capital_approvals_on_working_capital_id"
  end

  create_table "working_capital_mutations", force: :cascade do |t|
    t.bigint "working_capitals_id"
    t.datetime "publish_date"
    t.string "mutate_by_id"
    t.string "mutate_by_name"
    t.integer "amount"
    t.string "sender_office_id"
    t.string "receiving_office_id"
    t.string "sender_office_name"
    t.string "receiving_office_name"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "transfer_method", default: 1
    t.string "sender_attachment"
    t.string "recipient_attachment"
    t.string "sender_office_code"
    t.integer "status"
    t.integer "mutation_type"
    t.bigint "working_capital_id"
    t.index ["deleted_at"], name: "index_working_capital_mutations_on_deleted_at"
    t.index ["working_capital_id"], name: "index_working_capital_mutations_on_working_capital_id"
    t.index ["working_capitals_id"], name: "index_working_capital_mutations_on_working_capitals_id"
  end

  create_table "working_capitals", force: :cascade do |t|
    t.string "requested_office_id"
    t.string "requested_office_name"
    t.integer "amount"
    t.integer "status", default: 0
    t.string "created_by_id"
    t.string "updated_by_id"
    t.string "deleted_by_id"
    t.datetime "deleted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "office_allowed", array: true
    t.string "code", limit: 50
    t.string "attachment", limit: 255
    t.integer "capital_type", default: 0
    t.integer "cash_from", default: 0
    t.index ["deleted_at"], name: "index_working_capitals_on_deleted_at"
  end

end
