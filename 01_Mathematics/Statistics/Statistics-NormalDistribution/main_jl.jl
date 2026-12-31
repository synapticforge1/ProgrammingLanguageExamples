# Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (standard library only: no Distributions or Gadfly package, the histogram is text). See ATTRIBUTION.md.
# Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
# Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
# Nine decimals (D74): later ones depend on the order of the additions and on the math library.
# Native support: randn(); the Distributions package has rand(Normal(50, 4)).
using Printf, Statistics

# n normal values by Box-Muller; the uniform values are never 0
function normal_values(mu, sigma, n)
    state = 1
    uniform() = (state = state * 48271 % 2147483647) / 2147483647
    data = Float64[]
    while length(data) < n
        r = sigma * sqrt(-2 * log(uniform()))
        angle = 2 * pi * uniform()
        push!(data, mu + r * cos(angle), mu + r * sin(angle))
    end
    return data[1:n]
end

function histogram(data, nbins)
    lo, hi = extrema(data)
    width = (hi - lo) / nbins
    bins = zeros(Int, nbins)
    for x in data
        bins[min(floor(Int, (x - lo) / width), nbins - 1) + 1] += 1 # the largest value lies on the last edge
    end
    println("Histogram data:")
    for (i, count) in enumerate(bins)
        start = lo + (i - 1) * width
        @printf("Bin %d: [%.2f, %.2f] Count: %d\n", i, start, start + width, count)
    end
end

data = normal_values(50, 4, 100000)
@printf("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values\n",
    mean(data), std(data, corrected=false), maximum(data), minimum(data), length(data))
histogram(data, 50)
