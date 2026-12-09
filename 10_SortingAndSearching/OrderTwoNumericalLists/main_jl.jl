# Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the shared test data and stdlib-only use (Primes/Combinatorics dropped). See ATTRIBUTION.md.
function islexless(a::AbstractArray{<:Real}, b::AbstractArray{<:Real})
    for (x, y) in zip(a, b)
        x != y && return x < y
    end
    return length(a) < length(b)
end

lists = [
    [1, 2, 3, 4, 5], [1, 2, 1, 5, 2, 2], [1, 2, 1, 5, 2], [1, 2, 1, 5, 2],
    [1, 2, 1, 3, 2], [1, 2, 0, 4, 4, 0, 0, 0], [1, 2, 0, 4, 4, 1, 0, 0],
]
for (i, l) in enumerate(lists)
    println("list$i : [", join(l, ", "), "]")
end
println()
for i in 1:length(lists)-1
    # a > b  <=>  b < a
    println("list$i > list$(i + 1) = ", islexless(lists[i+1], lists[i]) ? "True" : "False")
end
