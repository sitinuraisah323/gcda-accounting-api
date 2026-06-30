class ClassificationSerializer < ActiveModel::Serializer
  attributes :id, :name, :prefix, :ledger_url, :locked
  has_many :sub_classifications

  def ledger_url
    "#{ENV['BASE_URL']}/api/v1/ledgers/class/#{object.id}"
  end

  def prefix
    "#{object.prefix}000000000"[0..9]
  end
end
