# Compiled by mrbc in mayhem/test.sh, then run from the .mrb with `picoruby -b`.
def fib(n) = n < 2 ? n : fib(n - 1) + fib(n - 2)
puts "mrbc.bytecode\t#{[fib(10), :fib.to_s, [1, 2, 3].sum].inspect}"
