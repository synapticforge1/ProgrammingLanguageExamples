# Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.x syntax and the shared test data. See ATTRIBUTION.md.
const N = 10
const GOAL = 10^6

# Park-Miller "minstd" generator, the same in every language: state starts at 1.
const STATE = Ref(1)

function randrange(n)
    STATE[] = STATE[] * 48271 % 2147483647
    return STATE[] % n
end

function oneofn(n::T) where {T<:Integer}
    0 < n || error("n = ", n, ", but it should be positive.")
    oon = 1
    for i in 2:n
        randrange(i) == 0 || continue
        oon = i
    end
    return oon
end

nhist = zeros(Int, N)
for i in 1:GOAL
    nhist[oneofn(N)] += 1
end

println(nhist)
