# Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The RC code throws for a negative n; this one catches that and prints None.
function fib(n)
    if n < 0
        throw(ArgumentError("negative arguments not allowed"))
    end
    aux(m) = m < 2 ? one(m) * m : aux(m-1) + aux(m-2)
    aux(n)
end

for n in [-1, 0, 1, 2, 3, 4, 5, 10]
    try
        println("Fib(", n, ") = ", fib(n))
    catch e
        println("Fib(", n, ") = None")
    end
end
