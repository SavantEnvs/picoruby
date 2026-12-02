# Known-answer cases for mayhem/test.sh: each line prints "<name>\t<value>",
# and test.sh compares the lines with mayhem/oracle/expected.txt.
def check(name)
  v = yield
  puts "#{name}\t#{v.inspect}"
rescue => e
  puts "#{name}\tERROR #{e.class}"
end
require 'json'
require 'yaml'
check("json.parse")    { JSON.parse('{"a":[1,2.5,"x",null,true],"b":{"c":-3}}') }
check("json.generate") { JSON.generate({ "k" => [1, "two", nil, false, 1.5] }) }
check("json.error")    { JSON.parse('{"a":') rescue "rejected" }
check("yaml.load")     { YAML.load("a: 1\nb:\n  - x\n  - \"y\"\nc: {d: 2.5}\n") }
check("yaml.dump")     { YAML.load(YAML.dump({ "n" => [1, 2], "s" => "t" })) }
check("marshal.load")  { Marshal.load("\x04\x08[\x07i\x06I\"\x06a\x06:\x06ET") }
check("marshal.round") { Marshal.load(Marshal.dump([1, "s", :sym, { "h" => 2.5 }, nil, true])) }
check("regexp.match")  { m = /(\d+)-(\w+)/.match("id 42-abc!"); [m[0], m[1], m[2], m.pre_match] }
check("regexp.scan")   { "a1b22c333".scan(/\d+/) }
check("regexp.gsub")   { "hello world".gsub(/o(.)/) { |s| s.upcase } }
check("regexp.split")  { "a, b,,c".split(/,\s*/) }
check("pack.unpack")   { "\x01\x02\x03\x04\xff\xff\xff\xff".unpack("CnL<") }
check("pack.pack")     { [65, 66, 258, -1].pack("CCs>l<").bytes }
check("pack.base64")   { ["hello"].pack("m").unpack("m") + ["aGk="].map { |s| s.unpack1("m") } }
check("time.at")       { t = Time.at(1700000000).utc; [t.year, t.month, t.day, t.hour, t.min, t.sec, t.wday] }
check("time.int64")    { Time.at(4102444800).utc.year }
check("time.utc")      { Time.utc(2024, 2, 29, 23, 59, 59).to_i }
check("time.arith")    { (Time.at(100) + 50 - Time.at(20)).to_i }
check("sprintf")       { sprintf("%05.2f|%-4s|%x|%+d|%o|%b|%e", 3.14159, "ab", 255, 7, 8, 5, 12345.678) }
check("string.format") { "%s=%d" % ["n", 42] }
require 'net/http'
check("http.parse")    { r = Net::HTTPResponse.parse("HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nX-Empty:\r\n\r\nhello\r\nworld"); [r.http_version, r.code, r.message, r["content-type"], r.read_body, r.success?] }
check("http.bad")      { Net::HTTPResponse.parse("FTP 200 OK\r\n") rescue "rejected" }
