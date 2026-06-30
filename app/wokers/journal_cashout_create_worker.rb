require 'json'
require 'base64'

class JournalCashoutCreateWorker
  include Sneakers::Worker

  queue_name = "#{ENV['rbmq_env']}-journal.cashout.create"
  from_queue queue_name, arguments: { 'x-dead-letter-exchange': "#{queue_name}-retry" }

  def work(msg)
    data = ActiveSupport::JSON.decode(msg)
    journal = Journals::JournalService.new(data: data, type: 'cashout').execute
    if journal.present?
      logger.info 'Success message Journal Cashout Worker'
      ack!
    else
      logger.fatal "Error message Journal Cashout Worker => #{journal.errors}"
      reject!
    end
  rescue StandardError => e
    logger.fatal "Error message Journal Cashout Worker => #{e.message}"
    reject!
  end
end
