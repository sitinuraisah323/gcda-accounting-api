class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true

  ransacker :created_at, type: :date do
    Arel.sql('date(created_at)')
  end
end
