class SubClassification < ApplicationRecord
  has_closure_tree
  acts_as_paranoid
  before_create :generate_prefix
  after_create :iterate_prefix_count

  attribute :name
  attribute :prefix
  attribute :prefix_count
  attribute :parent_id
  attribute :locked

  validates_uniqueness_of :prefix
  validates_presence_of :name
  validate :validates_parent
  has_many :accounts

  belongs_to :classification, optional: true

  def generate_prefix
    self.prefix = check_parent_prefix
  end

  def check_parent_prefix
    if parent.nil?
      classification.prefix + classification.prefix_count.to_s
    else
      parent.prefix + parent.prefix_count.to_s
    end
  end

  def iterate_prefix_count
    if parent.nil?
      classification.update(prefix_count: classification.prefix_count + 1,
                            locked: true)
    else
      parent.update(prefix_count: parent.prefix_count + 1,
                    locked: true)
    end
  end

  def validates_parent
    errors.add(:parent, 'Pilih satu Parent saja') unless parent_id.nil? ^ classification_id.nil?
  end
end
