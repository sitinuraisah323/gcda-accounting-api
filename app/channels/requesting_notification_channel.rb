# Requesting Channel
class RequestingNotificationChannel < ApplicationCable::Channel
  def subscribed
    # stream_from "some_channel"
    stream_from 'requesting_notification'
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
