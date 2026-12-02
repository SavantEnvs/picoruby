# Mayhem driver: ARGV[0] is the fuzz input file; run it through one stdlib parser.
# Ruby-level exceptions are expected outcomes of bad input; only a crash of the
# C code underneath (ASan/UBSan/SEGV) or a hang is a finding.
input = File.open(ARGV[0], "rb") { |f| f.read } || ""

# input = template NUL data
tmpl, data = input.split("\0", 2)
tmpl ||= ""
data ||= ""
begin
  ary = data.unpack(tmpl)
  ary.pack(tmpl)
rescue StandardError
end
