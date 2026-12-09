# Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the shared test data (own factoring code instead of the Primes package, Threads.@spawn tasks). See ATTRIBUTION.md.
# Tasks run in parallel when Julia starts with several threads (julia -t auto); with one thread they interleave.

const numbers = UInt64[112272537195293, 112582718962171, 112272537095293,
                       115280098190773, 115797840077099, 1099726829285419]

function lowest_factor(n::UInt64, start::UInt64 = UInt64(3))
    n % 2 == 0 && return UInt64(2)
    search_max = UInt64(floor(sqrt(Float64(n)))) + 1
    for i in start:2:(search_max - 1)
        n % i == 0 && return i
    end
    return n
end

function prime_factors(n::UInt64, lowest::UInt64)
    pf = UInt64[]
    while n > 1
        push!(pf, lowest)
        n ÷= lowest
        lowest = lowest_factor(n, max(lowest, UInt64(3)))
    end
    return pf
end

# One task per number; fetch in input order, so output never depends on completion order.
tasks = [Threads.@spawn lowest_factor(n) for n in numbers]
lowest = fetch.(tasks)

println("For these numbers:")
foreach(println, numbers)

best = 1
for i in 2:length(numbers)
    if lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best])
        global best = i
    end
end
println("The one with the largest minimum prime factor is $(numbers[best]):")
println("All its prime factors in order are: [", join(prime_factors(numbers[best], lowest[best]), ", "), "]")
