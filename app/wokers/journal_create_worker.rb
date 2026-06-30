require 'json'
require 'base64'

class JournalCreateWorker
  include Sneakers::Worker

  queue_name = "#{ENV['rbmq_env']}-journal.transaction.create"
  from_queue queue_name, arguments: { 'x-dead-letter-exchange': "#{queue_name}-retry" }

  def work(msg)
    data = ActiveSupport::JSON.decode(msg)
    journal = Journals::JournalService.new(data: data, type: 'transaction').execute
    if journal.present?
      logger.info 'Success message JournalWorker'
      ack!
    else
      logger.fatal "Error message JournalWorker => #{journal}"
      reject!
    end
  rescue StandardError => e
    logger.fatal "Error message JournalWorker => #{e.message}"
    reject!
  end
end
