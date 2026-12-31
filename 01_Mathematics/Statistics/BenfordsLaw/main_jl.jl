# Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The plot of the Rosetta Code program is left out (it needs the Plots package).
using Printf

# Benford's Law
P(d) = log10(1+1/d)

function benford(numbers)
    firstdigit(n) = last(digits(n))
    counts = zeros(9)
    foreach(n -> counts[firstdigit(n)] += 1, numbers)
    counts ./ sum(counts)
end

struct Fibonacci end
Base.iterate(::Fibonacci, (a, b) = big.((0, 1))) = b, (b, a + b)

sample = Iterators.take(Fibonacci(), 1000)

observed = benford(sample)
expected = P.(1:9)

table = Real[1:9 observed expected]

@printf("%-12s%-12s%-12s\n", "digit", "actual", "expected")
foreach(i -> @printf("%-12d%-12.6f%-12.6f\n", table[i,:]...), 1:9)
