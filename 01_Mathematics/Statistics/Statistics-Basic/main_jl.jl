# Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (deviation divided by n, not n - 1; labels from 0.0); the second method is added. See ATTRIBUTION.md.
# Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
using Printf
using Statistics

const state = Ref(1)

function nextnumber()
    state[] = state[] * 48271 % 2147483647
    state[] / 2147483647
end

# standard deviation from the sums of the numbers and of their squares
function std2(numbers)
    n = length(numbers)
    sx = sum(numbers)
    sxx = sum(x -> x * x, numbers)
    sqrt(n * sxx - sx * sx) / n
end

function hist(numbers)
    maxwidth = 50
    h = fill(0, 10)
    for n in numbers
        h[ceil(Int, 10n)] += 1
    end
    mx = maximum(h)
    for (n, i) in enumerate(h)
        @printf("%3.1f: %s\n", (n - 1) / 10, "+" ^ (i * maxwidth ÷ mx))
    end
end

for i in 1:5
    n = [nextnumber() for _ in 1:10 ^ i]
    println("\n##\n## $(10 ^ i) numbers\n##")
    @printf("  Naive  method: sd: %8.6f, mean: %8.6f\n", std(n, corrected = false), mean(n))
    @printf("  Second method: sd: %8.6f, mean: %8.6f\n\n", std2(n), mean(n))
    hist(n)
    println()
end
