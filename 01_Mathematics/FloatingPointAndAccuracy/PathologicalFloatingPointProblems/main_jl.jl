# Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The bank uses BigInt decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
using Printf
# arbitrary precision
setprecision(2000)

# Task 1
function seq(n)
    len = maximum(n)
    r = Vector{BigFloat}(undef, len)
    r[1] = 2
    if len > 1 r[2] = -4 end

    for i in 3:len
        r[i] = 111 - 1130 / r[i-1] + 3000 / (r[i-1] * r[i-2])
    end

    return r[n]
end

n = [3, 4, 5, 6, 7, 8, 20, 30, 50, 100]
v = seq(n)
for (i, s) in zip(n, v)
    println(@sprintf("%4d", i), " -> ", @sprintf("%.16f", s))
end
println()

# Task 2: decimal arithmetic with 500 significant digits, so the same balance (and the same rounding errors) as Python's decimal
const E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"

# value = m / 10^s, rounded to 500 significant digits, half to even
function round500(m::BigInt, s::Int)
    while true
        mag = abs(m)
        d = ndigits(mag)
        d <= 500 && return (m, s)
        k = d - 500
        p = big(10)^k
        q, r = divrem(mag, p)
        c = cmp(2r, p)
        if c > 0 || (c == 0 && isodd(q))
            q += 1
        end
        m = m < 0 ? -q : q
        s -= k
    end
end

# num / den with 16 decimals, half up
function ratio16(num::BigInt, den::BigInt)
    neg = (num < 0) != (den < 0)
    d = abs(den)
    q = (abs(num) * big(10)^16 * 2 + d) ÷ (2d)
    t = lpad(string(q), 17, '0')
    (neg && q != 0 ? "-" : "") * t[1:end-16] * "." * t[end-15:end]
end

function chaoticbankfund(years::Integer)
    digits = replace(E, "." => "")
    s0 = length(digits) - 1
    m, s = round500(parse(BigInt, digits) - big(10)^s0, s0)
    for y in 1:years
        m, s = round500(m * y, s)
        m, s = round500(m - big(10)^s, s)
    end
    return ratio16(m, big(10)^s)
end

println("Bank balance after 25 years =  ", chaoticbankfund(25))
println()
for year in 200:5:255
    println(year, " -> ", chaoticbankfund(year))
end
println()

# Task 3: solution with big float
f(a::Union{BigInt,BigFloat}, b::Union{BigInt,BigFloat}) =
    333.75b ^ 6 + a ^ 2 * ( 11a ^ 2 * b ^ 2 - b ^ 6 - 121b ^ 4 - 2 ) + 5.5b ^ 8 + a / 2b

println("rump(77617, 33096) =  ", @sprintf "%.16f" f(big(77617.0), big(33096.0)))
