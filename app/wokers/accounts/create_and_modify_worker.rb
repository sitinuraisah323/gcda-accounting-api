require 'json'
require 'base64'

module Accounts
  # worker class for create and modify
  class CreateAndModifyWorker
    include Sneakers::Worker

    queue_name = "#{ENV['rbmq_env']}-accounts.new_and_modify.create"
    from_queue queue_name, arguments: { 'x-dead-letter-exchange': "#{queue_name}-retry" }

    def work(msg)
      data = ActiveSupport::JSON.decode(msg)
      account = Accounts::CreateAndModifyService.new(data: data).execute
      if account.present?
        logger.info 'Account was successful created / modified'
        ack!
      else
        logger.fatal "Error message Account Worker => #{account.errors}"
        reject!
      end
    end
  end
end
