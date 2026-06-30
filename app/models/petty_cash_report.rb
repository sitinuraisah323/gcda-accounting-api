# Daily Cash
class PettyCashReport < ApplicationRecord
  self.inheritance_column = :_type_disabled
  acts_as_paranoid

  enum type: [:opening, :closing]
end
