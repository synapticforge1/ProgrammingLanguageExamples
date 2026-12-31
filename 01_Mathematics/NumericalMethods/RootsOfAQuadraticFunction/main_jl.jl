# Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed from the Rosetta Code version: a double root is -b / 2a (-sqrt(c / a) has the wrong sign when b < 0), and for
# b >= 0 the real roots are given in the order the shared output uses. Numbers print rounded to 14 significant
# digits (D74): the complex division changes the last digits.
using Printf

function quadroots(x::Real, y::Real, z::Real)
    a, b, c = promote(float(x), y, z)
    if a ≈ 0.0 return [-c / b] end
    Δ = b ^ 2 - 4a * c
    if Δ ≈ 0.0 return [-b / 2a] end
    if Δ < 0.0 Δ = complex(Δ) end
    d = sqrt(Δ)
    if b < 0.0
        d -= b
        return [d / 2a, 2c / d]
    else
        d = -d - b
        return d isa Complex ? [2c / d, d / 2a] : [d / 2a, 2c / d]
    end
end

# %.14g, plus ".0" on a whole number (Python's repr)
function num(x::Real)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

num(z::Complex) = real(z) == 0 ? num(imag(z)) * "i" : num(real(z)) * " + " * num(imag(z)) * "i"

a = [1.0, 6.0, 1.0, 1.0, 1.0, 1.0]
b = [22.0, -23.0, -1.0e9, 2.0, 0.0, 1.0]
c = [-1323.0, 20.0, 1.0, 1.0, 1.0, 1.0]

for (x, y, z) in zip(a, b, c)
    println("Equation($(num(x)), $(num(y)), $(num(z)))")
    r = quadroots(x, y, z)
    println(length(r) == 1 ? "X1,2 = $(num(r[1]))" : "X1 = $(num(r[1])), X2 = $(num(r[2]))")
end
