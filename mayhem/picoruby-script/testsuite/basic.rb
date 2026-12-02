class Foo
  attr_reader :x
  def initialize(x) = @x = x
  def <=>(o) = x <=> o.x
  include Comparable
end
a = (1..20).map { |i| Foo.new(i * 7 % 11) }.sort.map(&:x)
h = a.group_by(&:odd?).transform_values(&:sum)
s = "%s-%d" % ["v", h[true].to_i]
puts s.upcase.reverse, a.each_slice(3).to_a.inspect
begin; raise ArgumentError, "x"; rescue => e; puts e.message; end
