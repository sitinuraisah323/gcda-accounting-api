# Account Serialezer
class AccountSerializer < ActiveModel::Serializer
  attributes :id, :number, :name, :locked, :url

  def url
    "general_ledgers/#{number}/3"
  end
end
