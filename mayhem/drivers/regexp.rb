# Mayhem driver: ARGV[0] is the fuzz input file; run it through one stdlib parser.
# Ruby-level exceptions are expected outcomes of bad input; only a crash of the
# C code underneath (ASan/UBSan/SEGV) or a hang is a finding.
input = File.open(ARGV[0], "rb") { |f| f.read } || ""

# input = pattern NUL subject
pat, subj = input.split("\0", 2)
pat ||= ""
subj ||= ""
begin
  r = Regexp.new(pat)
  r.match(subj)
  r =~ subj
  subj.scan(r)
  subj.gsub(r, "x")
  subj.sub(r) { |m| m.to_s }
  subj.split(r)
  r.source
  r.inspect
rescue StandardError
end
