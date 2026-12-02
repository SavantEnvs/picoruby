# Mayhem driver: ARGV[0] is the fuzz input file, parsed as a raw HTTP response
# with picoruby-net-http's own parser (Net::HTTPClient#request hands it the bytes
# it read from the socket). Ruby-level exceptions are expected outcomes of bad
# input; only a crash of the C code underneath (ASan/UBSan/SEGV) or a hang is a finding.
input = File.open(ARGV[0], "rb") { |f| f.read } || ""

require 'net/http'
begin
  r = Net::HTTPResponse.parse(input)
  r.code; r.message; r.http_version
  r["Content-Type"]; r["content-length"]; r.get_fields("Transfer-Encoding")
  r.header.each { |k, v| "#{k}: #{v}" }
  r.read_body { |b| b.bytesize }
  r.success?; r.redirect?; r.error?; r.code_type; r.to_s
rescue StandardError
end
