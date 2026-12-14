# frozen_string_literal: true

require "protocol/http2/connection_context"

describe "RFC 9113 §6.5.3 SETTINGS validation before ACK" do
	include_context Protocol::HTTP2::ConnectionContext

	def before
		client.open!
		server.open!
		super
	end

	it "does not send SETTINGS ACK before rejecting invalid settings with GOAWAY" do
		# Send SETTINGS with invalid ENABLE_PUSH = 2 (RFC 9113 §6.5.2 requires PROTOCOL_ERROR)
		frame = Protocol::HTTP2::SettingsFrame.new
		frame.pack([[Protocol::HTTP2::Settings::ENABLE_PUSH, 2]])
		client.write_frame(frame)

		expect{server.read_frame}.to raise_exception(Protocol::HTTP2::ProtocolError)

		# First frame received by client MUST be GOAWAY, not a bogus SETTINGS ACK
		reply = client.framer.read_frame
		expect(reply).to be_a(Protocol::HTTP2::GoawayFrame)
	end
end
