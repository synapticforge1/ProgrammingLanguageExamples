# Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
Y = f -> (x -> x(x))(y -> f((t...) -> y(y)(t...)))

fac = f -> (n -> n < 2 ? 1 : n * f(n - 1))
fib = f -> (n -> n < 3 ? 1 : f(n - 1) + f(n - 2))

println("Factorial(1..10)   : ", join(Y(fac).(1:10), "  "))
println("Fibonacci(1..10)   : ", join(Y(fib).(1:10), "  "))
