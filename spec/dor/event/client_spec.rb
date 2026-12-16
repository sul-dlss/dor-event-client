# frozen_string_literal: true

RSpec.describe Dor::Event::Client do
  it 'has a version number' do
    expect(Dor::Event::Client::VERSION).not_to be_nil
  end

  describe '.create' do
    let(:create_operation) { instance_double(Dor::Event::Client::CreateOperation, create: true) }
    let(:channel_factory) { instance_double(Dor::Event::Client::RabbitChannelFactory) }

    before do
      allow(Socket).to receive(:gethostname).and_return('test-host')
      allow(Dor::Event::Client::RabbitChannelFactory).to receive(:new).and_return(channel_factory)
      allow(Dor::Event::Client::CreateOperation).to receive(:new).and_return(create_operation)
    end

    context 'when configured without app_name' do
      before do
        described_class.configure(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest')
      end

      it 'invokes CreateOperation' do
        expect(described_class.create(druid: 'druid:1234', type: 'test', data: {})).to be true
        expect(create_operation).to have_received(:create).with(druid: 'druid:1234', type: 'test', data: {})
      end

      it 'configures channel factory with default connection_name' do
        described_class.create(druid: 'druid:1234', type: 'test', data: {})
        expect(Dor::Event::Client::RabbitChannelFactory).to have_received(:new)
          .with(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest',
                connection_name: 'dor-event-client (test-host)')
      end

      it 'passes nil app_name to CreateOperation' do
        described_class.create(druid: 'druid:1234', type: 'test', data: {})
        expect(Dor::Event::Client::CreateOperation).to have_received(:new).with(channel: channel_factory, app_name: nil)
      end
    end

    context 'when configured with app_name' do
      before do
        described_class.configure(
          hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest', app_name: 'my-app'
        )
      end

      it 'configures channel factory with app-prefixed connection_name' do
        described_class.create(druid: 'druid:1234', type: 'test', data: {})
        expect(Dor::Event::Client::RabbitChannelFactory).to have_received(:new)
          .with(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest',
                connection_name: 'my-app:dor-event-client (test-host)')
      end

      it 'passes app_name to CreateOperation' do
        described_class.create(druid: 'druid:1234', type: 'test', data: {})
        expect(Dor::Event::Client::CreateOperation).to have_received(:new)
          .with(channel: channel_factory, app_name: 'my-app')
      end
    end
  end

  describe '#configure' do
    subject(:client) do
      described_class.configure(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest')
    end

    it 'returns Client class' do
      expect(client).to eq described_class
    end
  end
end
