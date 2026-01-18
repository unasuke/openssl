# frozen_string_literal: true

# Test script for SSLStream class
# Usage: LD_LIBRARY_PATH="/path/to/openssl/build/lib64:$LD_LIBRARY_PATH" ruby -Ilib test_sslstream.rb

require 'openssl'

puts "=== SSLStream Class Definition Test ==="

puts "OpenSSL::SSL::SSLStream defined: #{defined?(OpenSSL::SSL::SSLStream)}"
puts "SSLStream superclass: #{OpenSSL::SSL::SSLStream.superclass}"
puts "SSLStream < SSLSocket: #{OpenSSL::SSL::SSLStream < OpenSSL::SSL::SSLSocket}"

# Check methods
stream_methods = OpenSSL::SSL::SSLStream.instance_methods(false)
puts "SSLStream instance methods: #{stream_methods}"

# Check undefined methods
begin
  OpenSSL::SSL::SSLStream.new
rescue => e
  puts "SSLStream.new error: #{e.class}: #{e.message}"
end

puts "\n=== Undefined Methods Test ==="

# Check that methods are undefined
undef_methods = %w[connect connect_nonblock accept accept_nonblock hostname= session= session_reused?]

undef_methods.each do |m|
  has_method = OpenSSL::SSL::SSLStream.method_defined?(m)
  puts "#{m}: #{has_method ? "defined (unexpected)" : "undefined (correct)"}"
end

puts "\n=== Inherited Methods Test ==="

# Check inherited methods still work
inherited = %w[sysread syswrite stream_conclude pending]
inherited.each do |m|
  has_method = OpenSSL::SSL::SSLStream.method_defined?(m)
  puts "#{m}: #{has_method ? "inherited (correct)" : "missing (unexpected)"}"
end

puts "\n=== All tests completed ==="
