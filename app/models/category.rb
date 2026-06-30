class Category < ApplicationRecord
  acts_as_paranoid
  after_create :lock_parent

  attribute :name
  attribute :number
  attribute :description
  attr_accessor :regional_id

  default_scope { order(number: :asc) }

  has_many :accounts, index_errors: true
  belongs_to :parent, -> { with_deleted }, class_name: 'Category', optional: true
  has_many :categories, class_name: 'Category', foreign_key: 'parent_id'
  validates_uniqueness_of :name, :number
  validates_presence_of :name, :number
  validate :validate_prefix_length
  validates_presence_of :parent, unless: :skip_validation

  accepts_nested_attributes_for :accounts, allow_destroy: true
  accepts_nested_attributes_for :categories, allow_destroy: true

  def skip_validation
    is_parent == true
  end

  def lock_parent
    return if parent.nil?

    parent.update(locked: true)
  end

  def prefix_length
    is_parent == true ? 1 : 2
  end

  def validate_prefix_length
    errors.add(:length, "Panjang Nomor harusnya #{prefix_length}") unless number.length == prefix_length
  end
end
