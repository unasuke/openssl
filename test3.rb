# DNS over QUIC (DoQ) client example
# RFC 9250 - DNS over Dedicated QUIC Connections
#
# Usage: ruby test3.rb

require_relative "./lib/openssl"
require "resolv"
require "timeout"

DOQ_SERVER = "dns.adguard.com"
DOQ_PORT = 853
# QUERY_DOMAIN = "example.com"
QUERY_DOMAIN = "unasuke.com"

def measure(label)
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  result = yield
  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  puts "[TIMING] #{label}: #{(elapsed * 1000).round(2)} ms"
  result
end

def build_dns_query(domain, type = Resolv::DNS::Resource::IN::A)
  msg = Resolv::DNS::Message.new
  msg.id = 0  # DoQ requires Message ID = 0 (RFC 9250)
  msg.rd = 1  # Recursion Desired
  msg.add_question(domain, type)
  msg.encode
end

def parse_dns_response(data)
  Resolv::DNS::Message.decode(data)
end

puts "DNS over QUIC (DoQ) Client"
puts "=" * 50
puts "Server: #{DOQ_SERVER}:#{DOQ_PORT}"
puts "Query: #{QUERY_DOMAIN} A"
puts

# Setup QUIC context
ctx = OpenSSL::SSL::SSLContext.new
ctx.set_quic_context
ctx.alpn_protocols = ['doq']

puts "QUIC enabled: #{ctx.quic_enabled?}"

# Create UDP socket and connect
soc = measure("UDP socket create + connect") do
  s = UDPSocket.new
  s.connect(DOQ_SERVER, DOQ_PORT)
  s
end

# Create SSL socket
ssl = OpenSSL::SSL::SSLSocket.new(soc, ctx)
ssl.hostname = DOQ_SERVER
ssl.alpn_protocols = ['doq']

Timeout.timeout(10) do
  measure("QUIC handshake (ssl.connect)") do
    ssl.connect
  end
  puts "Connected! ALPN: #{ssl.alpn_protocol}"

  # Build DNS query
  dns_query = build_dns_query(QUERY_DOMAIN)
  puts "DNS query size: #{dns_query.bytesize} bytes"

  # DoQ framing: 2-byte length prefix (big-endian) + DNS message
  frame = [dns_query.bytesize].pack("n") + dns_query

  measure("write (send query)") do
    ssl.write(frame)
  end

  # Signal end of stream (send STREAM FIN)
  measure("stream_conclude (send FIN)") do
    ssl.stream_conclude
  end

  # Receive response
  length_bytes = measure("read length (2 bytes)") do
    ssl.read(2)
  end
  length = length_bytes.unpack1("n")
  puts "Response length: #{length} bytes"

  # Read DNS response
  response_data = measure("read response (#{length} bytes)") do
    ssl.read(length)
  end

  # Parse response
  response = parse_dns_response(response_data)
  puts
  puts "Response:"
  puts "-" * 50

  response.each_answer do |name, ttl, rdata|
    case rdata
    when Resolv::DNS::Resource::IN::A
      puts "  #{name} #{ttl} IN A #{rdata.address}"
    when Resolv::DNS::Resource::IN::AAAA
      puts "  #{name} #{ttl} IN AAAA #{rdata.address}"
    when Resolv::DNS::Resource::IN::CNAME
      puts "  #{name} #{ttl} IN CNAME #{rdata.name}"
    else
      puts "  #{name} #{ttl} #{rdata.class}"
    end
  end

  puts
  puts "Success! DoQ query completed."
end

measure("ssl.close") do
  ssl.close
end
soc.close
