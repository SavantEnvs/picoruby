# Mayhem driver: ARGV[0] is the fuzz input file; run it through one stdlib parser.
# Ruby-level exceptions are expected outcomes of bad input; only a crash of the
# C code underneath (ASan/UBSan/SEGV) or a hang is a finding.
input = File.open(ARGV[0], "rb") { |f| f.read } || ""

# input = a format string, applied to a few fixed argument lists
fmt = input
[
  [1, -2.5, "str", :sym, 2**62, nil],
  [3.14159, 0, -1, "", [1, 2]],
  [{ a: 1 }],
  [],
].each do |args|
  begin
    sprintf(fmt, *args)
    fmt % args
  rescue StandardError
  end
end
