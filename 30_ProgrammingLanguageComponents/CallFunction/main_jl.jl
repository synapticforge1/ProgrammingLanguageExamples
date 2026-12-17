# Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Adapted: the RC solution shows call forms; the shared functions are defined here (keyword arguments after the
# semicolon, x... for a variable number of arguments, an anonymous function for partial application).
fun1() = println("No arguments")

fun2(i) = println("One argument = ", i)

fun3(; i, j=0) = println("One required argument = ", i, ", one optional argument = ", j)

fun4(v...) = println("Variable number of arguments = ", collect(v))

fun5(i) = i * i

fun6(i, f) = f(i)

fun7(i) = i / 2.0

fun8(x) = y -> x * " " * y

fun1()                  # no arguments
fun2(2)                 # fixed number of arguments, one here
fun3(i=3)                 # optional argument, default value used here
fun4(4, 5, 6)           # variable number of arguments
fun3(j=8, i=7)          # named arguments, order unimportant
b = false
if b
    fun1()
else
    fun2(9)             # statement context
end
println(1 + fun6(4, fun5) + 3)   # first class context within an expression
println(fun5(5))                 # obtaining return value
println(round(Int, 2.6))         # built-in function
fun1()                  # subroutine (every function returns a value in Julia)
println(fun7(11))
println(fun8("Hello")("world"))
