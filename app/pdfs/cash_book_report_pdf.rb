require 'prawn'
require 'prawn/measurement_extensions'

# pdf class for cashbook report pdf
class CashBookReportPdf < Prawn::Document
  def initialize(ledgers, params)
    super({ top_margin: 35, page_layout: :portrait, page_size: 'A4' })
    @ledgers = ledgers
    @params = params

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
      text 'BUKU KAS', size: 10, align: :left
      y0_point = cursor
      move_down 10

      y1_point = cursor
      move_up y0_point - y1_point
      text "Tanggal: #{@date}", size: 8, align: :right
      move_down 10

      cash_book_table = []
      cash_book_table << ['<b>NO</b>', '<b>UNIT</b>',
                          '<b>REF CODE</b>', '<b>TGL</b>',
                          '<b>BLN</b>', '<b>THN</b>',
                          '<b>URAIAN</b>', '<b>PENERIMAAN</b>',
                          '<b>PENGELUARAN</b>']

      @ledgers.each_with_index do |cash_book, index|
        debit = (cash_book.amount if cash_book.transaction_type == 'debit').to_i
        credit = (cash_book.amount if cash_book.transaction_type == 'credit').to_i

        cash_book_table << [
          { content: (index + 1).to_s },
          { content: cash_book.office_name },
          { content: cash_book.ref_code },
          { content: cash_book.created_at.try(:strftime, '%d-%m-%Y').to_s, width: 50 },
          { content: cash_book.created_at.try(:strftime, '%B').to_s, width: 40 },
          { content: cash_book.created_at.try(:strftime, '%Y').to_s, width: 30 },
          { content: cash_book.description.to_s },
          { content: price_format(debit).to_s, align: :right, width: 60 },
          { content: price_format(credit).to_s, align: :right, width: 60 }
        ]
      end

      cash_book_table << ['', '', '', '', '', '', '<b>JUMLAH</b>',
                          { content: "<b>#{price_format(@ledgers.debit.sum(:amount))}</b>", align: :right },
                          { content: "<b>#{price_format(@ledgers.credit.sum(:amount))}</b>", align: :right }]

      table_config = {
        header: true,
        cell_style: {
          inline_format: true,
          size: 8
        }
      }

      table(cash_book_table, table_config) do |table|
        table.cells.row(0).borders = [:left, :top, :bottom, :right]
      end
    end
  end

  def price_format(value)
    ActionController::Base.helpers.number_to_currency(value, unit: '', strip_insignificant_zeros: true)
  end
end
