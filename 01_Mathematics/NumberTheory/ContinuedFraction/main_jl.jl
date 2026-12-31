# Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed: the RC code used doubles (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
# (the backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with BigInt) and the 50 digits come from one long division, rounded half to even.
function calc(f, n)
    p, q = big(0), big(1)
    for ni in n:-1:1
        a, b = f(ni)
        p, q = b * q, a * q + p
    end
    r = f(0)[1] * q + p
    quo, rem = divrem(r * big(10)^50, q)
    c = cmp(2rem, q)
    if c > 0 || (c == 0 && isodd(quo))
        quo += 1
    end
    s = lpad(string(quo), 51, '0')
    return s[1:end-50] * "." * s[end-49:end]
end

fs = [n -> n > 0 ? (2, 1) : (1, 1),
      n -> (n > 0 ? n : 2, n > 1 ? n - 1 : 1),
      n -> (n > 0 ? 6 : 3, (2n - 1)^2)]
names = ["sqrt(2) ~ ", "e       ~ ", "pi      ~ "]
for i in 1:3
    println(names[i], calc(fs[i], 200))
end
