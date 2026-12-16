# frozen_string_literal: true

module Dor
  module Event
    class Client
      # Create an Event
      class CreateOperation
        def initialize(channel:, app_name: nil)
          @channel = channel
          @app_name = app_name
        end

        # @param druid [String] object identifier
        # @param type [String] a type for the event, e.g., publish, shelve
        # @param data [Hash] an unstructured hash of event data
        # @return [Boolean] true if successful
        def create(druid:, type:, data:)
          message = { druid: druid, event_type: type, data: data }
          publish_opts = { routing_key: type, app_id: app_name }.compact
          channel.topic('sdr.objects.event').publish(message.to_json, **publish_opts)

          true
        end

        private

        attr_reader :channel, :app_name
      end
    end
  end
end
