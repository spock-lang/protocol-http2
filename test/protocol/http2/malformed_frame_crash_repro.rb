# frozen_string_literal: true

require "protocol/http2/connection_context"
require "protocol/http2/data_frame"
require "protocol/http2/headers_frame"
require "protocol/http2/goaway_frame"
require "protocol/http2/push_promise_frame"

describe "RFC 9113 malformed frame decoding" do
	include_context Protocol::HTTP2::ConnectionContext

	it "raises ProtocolError instead of NoMethodError on empty PADDED DATA frame" do
		frame = Protocol::HTTP2::DataFrame.new(1, Protocol::HTTP2::PADDED, Protocol::HTTP2::DataFrame::TYPE, 0, "".b)
		expect{frame.unpack}.to raise_exception(Protocol::HTTP2::ProtocolError)
	end

	it "raises ProtocolError instead of returning nil on truncated PRIORITY HEADERS frame" do
		frame = Protocol::HTTP2::HeadersFrame.new(1, Protocol::HTTP2::PRIORITY | Protocol::HTTP2::END_HEADERS, Protocol::HTTP2::HeadersFrame::TYPE, 2, [0, 1].pack("CC"))
		expect{frame.unpack}.to raise_exception(Protocol::HTTP2::ProtocolError)
	end

	it "raises FrameSizeError on GOAWAY frame shorter than 8 bytes" do
		frame = Protocol::HTTP2::GoawayFrame.new(0, 0, Protocol::HTTP2::GoawayFrame::TYPE, 2)
		expect{frame.read_payload(StringIO.new([0, 1].pack("CC")))}.to raise_exception(Protocol::HTTP2::FrameSizeError)
	end

	it "raises ProtocolError on GOAWAY frame with non-zero stream_id" do
		frame = Protocol::HTTP2::GoawayFrame.new(1, 0, Protocol::HTTP2::GoawayFrame::TYPE, 8)
		expect{frame.read_payload(StringIO.new([0, 0].pack("NN")))}.to raise_exception(Protocol::HTTP2::ProtocolError)
	end

	it "raises FrameSizeError on PUSH_PROMISE frame shorter than 4 bytes" do
		frame = Protocol::HTTP2::PushPromiseFrame.new(1, Protocol::HTTP2::END_HEADERS, Protocol::HTTP2::PushPromiseFrame::TYPE, 2, [0, 1].pack("CC"))
		expect{frame.unpack}.to raise_exception(Protocol::HTTP2::FrameSizeError)
	end
end
