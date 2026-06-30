module SlackNotifier
  CLIENT = Slack::Notifier.new ENV['SLACK']
end
