def fib(n) = n < 2 ? n : fib(n-1) + fib(n-2)
case [1, [2, 3]]
in [a, [b, *c]] then p a, b, c
end
x = ->(y, z: 2, **kw, &blk) { y + z }
p fib(10), x.(1), "#{:sym}"<<"s", %w[a b], 1r rescue nil
