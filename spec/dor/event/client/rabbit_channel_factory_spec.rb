# frozen_string_literal: true

RSpec.describe Dor::Event::Client::RabbitChannelFactory do
  describe '#connection' do
    context 'when configured' do
      subject(:factory) { described_class.new(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest') }

      let(:session) { instance_double(Bunny::Session, start: nil, create_channel: channel) }

      let(:channel) { instance_double(Bunny::Channel) }

      before do
        allow(Socket).to receive(:gethostname).and_return('test-host')
        allow(Bunny).to receive(:new).and_return(session)
      end

      it 'returns connection with default connection_name' do
        expect(factory.send(:channel)).to be channel
        expect(Bunny).to have_received(:new)
          .with(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest',
                connection_name: 'dor-event-client (test-host)')
      end
    end

    context 'when configured with connection_name' do
      subject(:factory) do
        described_class.new(
          hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest',
          connection_name: 'my-app:dor-event-client (test-host)'
        )
      end

      let(:session) { instance_double(Bunny::Session, start: nil, create_channel: channel) }
      let(:channel) { instance_double(Bunny::Channel) }

      before do
        allow(Bunny).to receive(:new).and_return(session)
      end

      it 'passes connection_name to Bunny' do
        expect(factory.send(:channel)).to be channel
        expect(Bunny).to have_received(:new)
          .with(hostname: 'localhost', vhost: '/', username: 'guest', password: 'guest',
                connection_name: 'my-app:dor-event-client (test-host)')
      end
    end

    context 'when not configured' do
      subject(:factory) { described_class.new(hostname: nil, vhost: nil, username: nil, password: nil) }

      it 'raises' do
        expect do
          factory.send(:channel)
        end.to raise_error(Dor::Event::Client::Error, 'hostname has not yet been configured')
      end
    end
  end
end
