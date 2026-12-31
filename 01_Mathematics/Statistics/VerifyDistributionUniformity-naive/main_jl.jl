# Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
using Printf

const M = Int64(2147483647)
const state = Ref(Int64(1))

function dice5()
    state[] = state[] * 48271 % M
    return state[] * 5 ÷ M + 1
end

# rep throws of the five-sided dice
dice5(rep::Int) = [dice5() for _ in 1:rep]

function distcheck(f::Function, rep::Int=10000, Δ::Real=3)
    smpl = f(rep)
    counts = Dict(k => count(smpl .== k) for k in unique(smpl))
    expected = rep ÷ length(counts)
    maxerror = floor(Int, expected * Δ / 100)
    println("Repetitions = $rep, Expected = $expected")
    println("Tolerance = $Δ%, Max Error = $maxerror\n")
    println("Integer   Occurrences   Error  Acceptable")
    for k in sort(collect(keys(counts)))
        err = abs(counts[k] - expected)
        @printf("  %d        %5d      %5d     %s\n", k, counts[k], err, err ≤ maxerror ? "Yes" : "No")
    end
    noobs = count(x -> abs(x - expected) > maxerror, values(counts))
    println("\nAcceptable overall: ", noobs > 0 ? "No" : "Yes")
    return counts
end

# Dice5 check
distcheck(dice5, 1_000_000, 0.5)
println()
distcheck(dice5, 100_000, 0.5)
