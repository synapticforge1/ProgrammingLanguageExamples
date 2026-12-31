# Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign by subtracting a full turn instead of %, each value rounded to 4 decimals, no Format package). See ATTRIBUTION.md.
function norm(a, n)
    while a <= -n
        a += n
    end
    while a >= n
        a -= n
    end
    a
end

d2d(d) = norm(d, 360)
g2g(g) = norm(g, 400)
m2m(m) = norm(m, 6400)
r2r(r) = norm(r, 2π)
d2g(d) = d2d(d) * 10 / 9
d2m(d) = d2d(d) * 160 / 9
d2r(d) = d2d(d) * π / 180
g2d(g) = g2g(g) * 9 / 10
g2m(g) = g2g(g) * 16
g2r(g) = g2g(g) * π / 200
m2d(m) = m2m(m) * 9 / 160
m2g(m) = m2m(m) / 16
m2r(m) = m2m(m) * π / 3200
r2d(r) = r2r(r) * 180 / π
r2g(r) = r2r(r) * 200 / π
r2m(r) = r2r(r) * 3200 / π
same(a) = a

# Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
# double, its exact error e comes from Dekker's two-product (no fma needed).
function fmt(x::Float64)
    a = abs(x)
    p = a * 10000.0
    c = 134217729.0 * a
    ah = c - (c - a)
    al = a - ah
    e = (ah * 10000.0 - p) + al * 10000.0
    r = floor(p)
    t = (p - r) - 0.5
    n = Int(r)
    if t > 0 || (t == 0 && e > 0)
        n += 1
    elseif t == 0 && e == 0 && n % 2 == 1
        n += 1
    end
    frac = rstrip(lpad(n % 10000, 4, '0'), '0')
    if isempty(frac)
        frac = "0"
    end
    string(x < 0 ? "-" : "", n ÷ 10000, ".", frac)
end

function testangles(angles)
    names = ["Degrees", "Gradians", "Mils", "Radians"]
    normal = [d2d, g2g, m2m, r2r]
    convert = [[same, d2g, d2m, d2r], [g2d, same, g2m, g2r], [m2d, m2g, same, m2r], [r2d, r2g, r2m, same]]
    println(rpad("Angle", 16), rpad("Normalized", 16), rpad("Unit", 16), rpad("Degrees", 16), rpad("Gradians", 16),
            rpad("Mils", 16), "Radians")
    for angle in angles, i in 1:4
        n = normal[i](angle)
        print(rpad(fmt(angle), 16), rpad(fmt(n), 16), rpad(names[i], 16))
        println(rpad(fmt(convert[i][1](n)), 16), rpad(fmt(convert[i][2](n)), 16), rpad(fmt(convert[i][3](n)), 16),
                fmt(convert[i][4](n)))
    end
end

testangles([-2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16.0, 57.2957795, 359.0, 399.0, 6399.0, 1000000.0])
