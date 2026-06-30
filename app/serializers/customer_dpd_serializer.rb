# Serializer
class CustomerDpdSerializer < ActiveModel::Serializer
  attributes :id, :name, :phone_number, :address, :dpd_os, :dpd_noa

  def phone_number
    object.try(:customer_contact).try(:phone_number)
  end

  def address
    object.try(:customer_contact).try(:residence_address)
  end
end
