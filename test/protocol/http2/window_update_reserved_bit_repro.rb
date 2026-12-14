# frozen_string_literal: true

require "protocol/http2/window_update_frame"
require "protocol/http2/connection_context"

describe "RFC 9113 §6.9 WINDOW_UPDATE reserved bit" do
	include_context Protocol::HTTP2::ConnectionContext

	def before
		client.open!
		server.open!
		super
	end

	it "ignores the reserved high bit when unpacking window size increment" do
		frame = Protocol::HTTP2::WindowUpdateFrame.new(0, 0, Protocol::HTTP2::WindowUpdateFrame::TYPE, 4)
		frame.read_payload(StringIO.new([0x80000001].pack("N")))

		expect(frame.unpack).to be == 1
	end

	it "expands remote connection window without spurious FlowControlError when reserved bit is set" do
		before_available = server.remote_window.available
		raw = [0, 4, Protocol::HTTP2::WindowUpdateFrame::TYPE, 0, 0, 0x80000001].pack("CnCCNN")
		sockets.first.write(raw)
		sockets.first.flush

		server.read_frame

		expect(server.remote_window.available).to be == before_available + 1
	end
end
