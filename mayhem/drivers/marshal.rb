# Mayhem driver: ARGV[0] is the fuzz input file; run it through one stdlib parser.
# Ruby-level exceptions are expected outcomes of bad input; only a crash of the
# C code underneath (ASan/UBSan/SEGV) or a hang is a finding.
input = File.open(ARGV[0], "rb") { |f| f.read } || ""

begin
  obj = Marshal.load(input)
  Marshal.dump(obj)
rescue StandardError
end
