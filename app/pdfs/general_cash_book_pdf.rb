require 'prawn'
require 'prawn/measurement_extensions'
class GeneralCashBookPdf < Prawn::Document
  def initialize(ledgers, cash_books, office, params, open_balance, closing_balance)
    super({ top_margin: 35, page_layout: :portrait, page_size: 'A4' })
    @ledgers = ledgers
    @cash_books = cash_books
    @office = office
    @params = params
    @opening_balance = open_balance
    @closing_balance = closing_balance

    @date = if @params[:q][:created_at_lteq].present?
              "#{@params[:q][:created_at_gteq].to_date.try(:strftime, '%Y-%m-%d')} - #{@params[:q][:created_at_lteq].to_date.try(:strftime, '%Y-%m-%d')}"
            else
              @params[:q][:created_at_gteq]
            end
    first_page
  end

  def first_page
    wrapper_height = bounds.height
    wrapper_width = bounds.width

    bounding_box([0, bounds.height], width: wrapper_width, height: wrapper_height) do
      text 'BUKU KAS GABUNGAN UNIT', size: 10, align: :left
      y0_point = cursor
      text @office.to_s, size: 9, align: :left
      move_down 10

      y1_point = cursor
      move_up y0_point - y1_point
      text "Tgl: #{@date}", size: 8, align: :right
      move_down 10

      cash_book_table = []
      cash_book_table << ['<b>TANGGAL</b>', '<b>KETERANGAN</b>', '<b>PENERIMAAN</b>', '<b>PENGELUARAN</b>', '<b>SISA SALDO</b>']
      cash_book_table << ['', '<b>SALDO AWAL</b>', '', '', { content: "<b>#{price_format(@opening_balance)}</b>", align: :right }]

      @ledgers.each do |cash_book|
        debit = (cash_book.amount if cash_book.transaction_type == 'debit').to_i
        credit = (cash_book.amount if cash_book.transaction_type == 'credit').to_i

        cash_book_table << [
          { content: cash_book.journal.publish_date.try(:strftime, '%Y-%m-%d').to_s },
          { content: cash_book.description.to_s },
          { content: price_format(debit).to_s, align: :right },
          { content: price_format(credit).to_s, align: :right },
          { content: price_format(cash_book.try(:cash_balance)), align: :right }
        ]
      end

      cash_book_table << ['', '<b>JUMLAH</b>',
                          { content: "<b>#{price_format(@cash_books.debit.sum(:amount))}</b>", align: :right },
                          { content: "<b>#{price_format(@cash_books.credit.sum(:amount))}</b>", align: :right }, '']
      cash_book_table << ['', '<b>SALDO AKHIR</b>', '', '', { content: "<b>#{price_format(@closing_balance)}</b>", align: :right }]

      table_config = {
        header: true,
        cell_style: {
          inline_format: true,
          size: 8
        }
      }

      table(cash_book_table, table_config) do |table|
        # row header
        table.cells.row(0).borders = [:left, :top, :bottom]
        table.cells.row(0).columns(4).borders = [:right, :top, :bottom, :left]
        # row saldo awal
        table.cells.row(1).borders = [:left, :bottom]
        table.cells.row(1).columns(-1).borders = [:left, :right, :bottom]
        # table.cells.row(1).columns(4).borders = [:right, :bottom]
        # row body
        if @ledgers.present?
          table.cells.row(-3).borders = [:bottom, :left]
          table.cells.row(-3).columns(4).borders = [:right, :left, :bottom]
          table.cells.row(2..-4).borders = [:left]
          table.cells.row(1..-4).columns(4).borders = [:right, :left]
          table.cells.row(1).columns(4).borders = [:right, :left, :bottom]
        else
          table.cells.row(0).columns(0).borders = [:bottom, :left, :top]
          table.cells.row(1).columns(0..1).borders = [:right, :bottom, :left]
          table.cells.row(1).columns(2..3).borders = [:right]
          table.cells.row(2).borders = [:right, :bottom]
          table.cells.row(3).borders = [:right]
        end

        # rof total
        table.cells.row(-2).columns(0).borders = [:left, :bottom]
        table.cells.row(-2).columns(1).borders = [:bottom, :right]
        # row saldo akhir
        table.cells.row(-1).borders = [:bottom]
        table.cells.row(-1).columns(0).borders = [:left, :bottom]
        table.cells.row(-1).columns(4).borders = [:right, :bottom]
      end
    end
  end

  def price_format(value)
    ActionController::Base.helpers.number_to_currency(value, unit: '', strip_insignificant_zeros: true)
  end
end
