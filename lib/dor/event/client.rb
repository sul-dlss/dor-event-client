# frozen_string_literal: true

require 'active_support'
require 'active_support/core_ext/module/delegation'
require 'active_support/core_ext/object/json'
require 'active_support/json'
require 'bunny'
require 'singleton'
require 'socket'
require 'zeitwerk'

loader = Zeitwerk::Loader.new
loader.inflector = Zeitwerk::GemInflector.new(__FILE__)
loader.push_dir(File.absolute_path("#{__FILE__}/../../.."))
loader.setup

module Dor
  module Event
    # Client for event services.
    class Client
      include Singleton

      # Base class for Dor::Event::Client exceptions
      class Error < StandardError; end

      delegate :create, to: :create_operation

      class << self
        def configure(hostname:, vhost:, username:, password:, app_name: nil)
          instance.hostname = hostname
          instance.vhost = vhost
          instance.username = username
          instance.password = password
          instance.app_name = app_name

          # Force channel and create_operation to be re-established when `.configure` is called
          instance.channel = nil
          instance.create_operation = nil

          self
        end

        delegate :create, to: :instance
      end

      attr_writer :hostname, :vhost, :username, :password, :app_name, :channel, :create_operation

      private

      attr_reader :hostname, :vhost, :username, :password, :app_name

      def channel
        @channel ||= RabbitChannelFactory.new(
          hostname: hostname,
          vhost: vhost,
          username: username,
          password: password,
          connection_name: connection_name
        )
      end

      def connection_name
        prefix = [app_name, 'dor-event-client'].compact.join(':')
        "#{prefix} (#{Socket.gethostname})"
      end

      def create_operation
        @create_operation ||= CreateOperation.new(channel: channel, app_name: app_name)
      end
    end
  end
end
