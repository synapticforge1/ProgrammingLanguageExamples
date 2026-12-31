# Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (the Format package, which is not in the standard library, is replaced by a commatize helper; the root list prints as main_py.py does). See ATTRIBUTION.md.
function integer_sqrt(x)
    @assert(x >= 0)
    q = one(x)
    while q <= x
        q <<= 2
    end
    z, r = x, zero(x)
    while q > 1
        q >>= 2
        t = z - r - q
        r >>= 1
        if t >= 0
            z = t
            r += q
        end
    end
    return r
end

function commatize(n)
    s = string(n)
    return replace(s, r"(?<=\d)(?=(\d{3})+$)" => ",")
end

println("The integer square root of integers from 0 to 65 are:")
for i in 0:65
    print(integer_sqrt(i), " ")
end
println()

println("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:")
println("power", " "^36, "7 ^ power", " "^49, "integer square root")
println("----- ", "-"^81, " ", "-"^41)
pow7 = big"7"
for i in 1:2:73
    println(lpad(i, 2), " ", lpad(commatize(pow7^i), 84), "   ",
        lpad(commatize(integer_sqrt(pow7^i)), 41))
end
