# Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
using Printf

leftRect(f, x, _) = f(x)
midRect(f, x, h) = f(x + h / 2)
rightRect(f, x, h) = f(x + h)
trapezium(f, x, h) = (f(x) + f(x + h)) / 2
simpson(f, x, h) = (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6
cube(x) = x * x * x
reciprocal(x) = inv(x)

function integrate(f, a, b, steps, meth)
    h = (b - a) / steps
    return h * sum(meth(f, a + i * h, h) for i in 0:steps-1)
end

for (a, b, steps, fun) in [
    (0, 1, 100, cube),
    (1, 100, 1000, reciprocal),
    (0, 5000, 5_000_000, identity),
    (0, 6000, 6_000_000, identity)]
    for note in ["steps", "steps and fractions"], rule in [leftRect, midRect, rightRect, trapezium, simpson]
        println(string(fun) * " integrated using " * string(rule))
        @printf("  from %.1f to %.1f (%d %s) = %.7f\n", a, b, steps, note, integrate(fun, a, b, steps, rule))
    end
end
