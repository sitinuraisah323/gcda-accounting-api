module Cashier
  class ForceCashierService
    def initialize(office_id)
      @cashier = DailyCash.where(office_id: office_id).last
      raise StandardError, 'Belum ada Kasir yang pernah Dibuka/Ditutup' if @cashier.nil?
    end

    def open_cashier
      raise StandardError, 'Belum ada Kasir yang pernah Dibuka/Ditutup' if @cashier.nil?

      @cashier.status = true
      @cashier.cashier_status = true
      @cashier.closing_report&.destroy
      'Kasir Berhasil DIbuka Kembali' if @cashier.save
    end
  end
end
