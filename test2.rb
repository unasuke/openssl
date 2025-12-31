require_relative "./lib/openssl"
require "resolv"
require "timeout"


# puts "TLS ================================="
# ctx = OpenSSL::SSL::SSLContext.new
# pp ctx.options
# ctx.alpn_protocols = ['http/1.0']
# puts "quic_enabled?=#{ctx.quic_enabled?}"
# soc = TCPSocket.new('unasuke.com', 443)
# ssl = OpenSSL::SSL::SSLSocket.new(soc, ctx)
# ssl.hostname = 'unasuke.com' # SNI
# ssl.connect
# ssl.write("GET /test.txt HTTP/1.0\r\n")
# ssl.write("Host: unasuke.com\r\n")
# ssl.write("Connection: close\r\n")
# ssl.write("\r\n")
# print ssl.read
# 
# ssl.close
# soc.close

puts "QUIC (demos/guide/quic-server-block.c)================================"
# ctx.quic_test
ctx = OpenSSL::SSL::SSLContext.new
ctx.set_quic_context
ctx.alpn_protocols = ['http/1.0']
pp ctx.options
puts "quic_enabled?=#{ctx.quic_enabled?}"
soc = UDPSocket.new
soc.connect("localhost", 4443) # cloudfront
ssl = OpenSSL::SSL::SSLSocket.new(soc, ctx)
puts "ssl.alpn_protocol: #{ssl.alpn_protocol}"
ssl.hostname = 'localhost' # SNI
# ssl.initial_peer_addr = soc.peeraddr[3] # こういうAPI
ssl.alpn_protocols = ['http/1.0']

Timeout.timeout(5) do
  ssl.connect
  # ssl.write("GET / HTTP/1.0\r\n")
  # ssl.write("Host: localhost\r\n")
  # ssl.write("Connection: close\r\n")
  # ssl.write("\r\n")
  pp ssl.write("ping\r\n\r\n")
  pp ssl.read(8)
  ssl.stream_conclude
end
ssl.close
soc.close

# puts "QUIC (unasuke.com)================================"
# # ctx.quic_test
# ctx = OpenSSL::SSL::SSLContext.new
# ctx.set_quic_context
# ctx.alpn_protocols = ['h3']
# pp ctx.options
# puts "quic_enabled?=#{ctx.quic_enabled?}"
# soc = UDPSocket.new
# soc.connect("unasuke.com", 443) # cloudfront
# ssl = OpenSSL::SSL::SSLSocket.new(soc, ctx)
# puts "ssl.alpn_protocol: #{ssl.alpn_protocol}"
# ssl.hostname = 'unasuke.com' # SNI
# ssl.alpn_protocols = ['h3']
# 
# Timeout.timeout(5) do
#   ssl.connect
#   ssl.write("GET /test.txt HTTP/1.0\r\n")
#   ssl.write("Host: unasuke.com\r\n")
#   ssl.write("Connection: close\r\n")
#   ssl.write("\r\n")
#   pp ssl.read(5)
# end
# ssl.close
# soc.close
# 
# puts "another TLS cxt ========================="
# ctx = OpenSSL::SSL::SSLContext.new
