# frozen_string_literal: true

require 'socket'

module Dor
  module Event
    class Client
      # Factory for creating Rabbit channel.
      # Note that that channel is lazily created.
      class RabbitChannelFactory
        def initialize(hostname:, vhost:, username:, password:, connection_name: nil)
          @hostname = hostname
          @vhost = vhost
          @username = username
          @password = password
          @connection_name = connection_name
        end

        delegate :topic, to: :channel

        private

        attr_reader :vhost, :username, :password

        def hostname
          @hostname || raise(Error, 'hostname has not yet been configured')
        end

        def connection_name
          @connection_name || "dor-event-client (#{Socket.gethostname})"
        end

        def channel
          @channel ||= begin
            connection = Bunny.new(hostname: hostname,
                                   vhost: vhost,
                                   username: username,
                                   password: password,
                                   connection_name: connection_name).tap(&:start)
            connection.create_channel
          end
        end
      end
    end
  end
end
