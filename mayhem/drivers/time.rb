# Mayhem driver: ARGV[0] is the fuzz input file; run it through one stdlib parser.
# Ruby-level exceptions are expected outcomes of bad input; only a crash of the
# C code underneath (ASan/UBSan/SEGV) or a hang is a finding.
input = File.open(ARGV[0], "rb") { |f| f.read } || ""

# input = up to six little-endian int64 values (zero-padded)
a, b, c, d, e, f = (input + ("\0" * 48))[0, 48].unpack("q<6")
[
  -> { t = Time.at(a); t.to_s; t.inspect; t.year; t.month; t.day; t.hour; t.wday; t.yday; t.to_i; t + c; t - d; t <=> Time.at(b) },
  -> { Time.at(a, b).usec },
  -> { Time.at(a.to_f / 1000.0).to_f },
  -> { Time.utc(a % 100000, b % 13, c % 32, d % 25, e % 61, f % 61).to_i },
  -> { Time.local(a % 100000, b % 13, c % 32, d % 25, e % 61, f % 61).to_s },
  -> { Time.new(a % 100000, b % 13, c % 32, d % 25, e % 61, f % 61).utc.inspect },
  -> { Time.at(a).utc.localtime.strftime("%Y-%m-%d %H:%M:%S %z") if Time.method_defined?(:strftime) },
  -> { (Time.at(a) - Time.at(b)).to_s },
].each do |op|
  begin
    op.call
  rescue StandardError
  end
end
