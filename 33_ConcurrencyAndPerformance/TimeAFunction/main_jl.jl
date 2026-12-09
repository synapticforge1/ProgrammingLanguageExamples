# Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), timing the shared functions of main_py.py instead of counting to 10^5 and 10^10; @elapsed replaces @time so the time goes to stderr. See ATTRIBUTION.md.
const reps = 10000

donothing() = nothing                       # "nothing" and "identity" are names in Base
myidentity(x) = x

qsort(l) = length(l) > 1 ?
    vcat(qsort(filter(y -> y < l[1], l[2:end])), [l[1]], qsort(filter(y -> y >= l[1], l[2:end]))) : l

show_list(v) = "[" * join(v, ", ") * "]"

# microseconds per call of f, measured with @elapsed
function report(label, f)
    f()  # compile first
    t = @elapsed for _ in 1:reps
        f()
    end
    println(stderr, label, " takes ", t * 1e6 / reps, " microseconds per call")
end

println("nothing() -> none")
report("nothing()", () -> donothing())
println("identity(1) -> ", myidentity(1))
report("identity(1)", () -> myidentity(1))
println("pow(2, 30) -> ", 2^30)
report("pow(2, 30)", () -> 2.0^30)
for n in 0:9
    println("qsort(range(", n, ")) -> ", show_list(qsort(collect(0:n-1))))
    report("qsort(range($n))", () -> qsort(collect(0:n-1)))
end
