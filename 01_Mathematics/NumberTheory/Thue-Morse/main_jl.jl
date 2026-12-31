# Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed from the RC program: prints the first 1, 2, 4, ... 64 terms, one line each.
function thuemorse(len::Int)
    rst = Vector{Int8}(undef, len)
    rst[1] = 0
    i, imax = 2, 1
    while i ≤ len
        while i ≤ len && i ≤ 2 * imax
            rst[i] = 1 - rst[i-imax]
            i += 1
        end
        imax *= 2
    end
    return rst
end

for k in 0:6
    println(join(thuemorse(2^k)))
end
