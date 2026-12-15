# Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the shared test data and the single-file form (D42). See ATTRIBUTION.md.
# Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.

# ---- the library (RC's hailstone.jl) ----
module Hailstone

function hailstone(n)
    ret = [n]
    while n > 1
        if n & 1 > 0
            n = 3n + 1
        else
            n = n ÷ 2
        end
        push!(ret, n)
    end
    return ret
end

export hailstone

# The library's own demo.
function librarymain()
    h = hailstone(27)
    n = length(h)
    println("hailstone(27) has $n elements, starts with $(h[1:4]) and ends with $(h[n-3:end]).")
    maxlen, maxn = maximum((length(hailstone(i)), i) for i in 1:99999)
    println("Maximum length $maxlen was found for hailstone($maxn) for numbers <100,000")
end

end

# ---- the client (RC's moduletest.jl) ----
using .Hailstone

function countstones(mi, mx)
    lengths2occurences = Dict()
    mostfreq = mi
    maxcount = 1
    for i in mi:mx
        h = hailstone(i)
        n = length(h)
        if haskey(lengths2occurences, n)
            newoccurences = lengths2occurences[n] + 1
            if newoccurences > maxcount
                maxcount = newoccurences
                mostfreq = n
            end
            lengths2occurences[n] = newoccurences
        else
            lengths2occurences[n] = 1
        end
    end
    mostfreq, maxcount
end

Hailstone.librarymain()

nlen, cnt = countstones(1, 99999)

println("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<100000, is $nlen. It occurs $cnt times.")
