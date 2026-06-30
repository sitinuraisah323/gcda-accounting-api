# Account Model
class Account < ApplicationRecord
  include PgSearch
  after_create :lock_parent
  before_destroy :validate_on_destroy
  before_create :set_old_attribute

  default_scope { order(number: :asc) }
  scope :exclude_cash, -> { where.not('number ILIKE ?', '%1110%') }

  validates_presence_of :name, :number, :code
  validates_uniqueness_of :name, :number, scope: :code
  # validate :validate_length
  validate :validate_prefix
  validate :validate_parent
  validates :number, format: { with: /\A\d+\z/, message: 'Nomor 0-9.' }

  belongs_to :category
  has_many :journal_entries
  has_many :ledger_items

  def validate_on_destroy
    raise StandardError, 'Akun Sudah terkunci' unless locked == false
  end

  def validate_length
    errors.add(:length, 'Penomoran Harus 7 Digit') unless number.length == 7
  end

  def lock_parent
    category.update(locked: true)
  end

  def validate_parent
    errors.add(:length, 'Kategori yang di Pilih Tidak Valid') unless category.is_parent == false
  end

  def validate_prefix
    errors.add(:length, "Prefix Penomoran harusnya #{category.number}") unless number[0..1] == category.number
  end

  def set_old_attribute
    self.account_number = number
    self.item = name
  end
end
