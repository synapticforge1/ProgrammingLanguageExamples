# Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
# A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
# extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
# The results go to stdout, the times to stderr.
using Printf

const END = 10.0

slope(t, y) = t * sqrt(y)

# The textbook form: works for any slope function and keeps every point.
function general(f, steps)
    h = END / steps
    ys = Vector{Float64}(undef, steps + 1)
    ys[1] = 1
    for i in 1:steps
        t, y = (i - 1) * h, ys[i]
        k1 = h * f(t, y)
        k2 = h * f(t + h / 2, y + k1 / 2)
        k3 = h * f(t + h / 2, y + k2 / 2)
        k4 = h * f(t + h, y + k3)
        ys[i + 1] = y + (k1 + 2k2 + 2k3 + k4) / 6
    end
    return ys[end]
end

# The same method with the slope written into the loop, and only the last point kept.
function written_out(y, steps)
    h = END / steps
    half, sixth = h / 2, h / 6
    for i in 0:steps - 1
        t = i * h
        mid = t + half
        a = t * sqrt(y)
        b = mid * sqrt(y + half * a)
        c = mid * sqrt(y + half * b)
        d = (t + h) * sqrt(y + h * c)
        y += sixth * (a + 2 * (b + c) + d)
    end
    return y
end

# Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
function extrapolation(f, steps)
    h = END / steps
    y = 1.0
    table = zeros(7)
    for i in 0:steps - 1
        t = i * h
        first = f(t, y)
        for k in 1:7
            parts = 2k
            part = h / parts
            before, now = y, y + part * first
            for s in 1:parts - 1
                before, now = now, before + 2 * part * f(t + s * part, now)
            end
            table[k] = (before + now + part * f(t + h, now)) / 2
            for j in k - 1:-1:1
                ratio = parts / 2j
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1)
            end
        end
        y = table[1]
    end
    return y
end

# Finishes one start value before it begins the next.
one_by_one(ys, steps) = map!(y -> written_out(y, steps), ys, ys)

# Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
# can use vector instructions. Julia's sqrt stops with an error below zero, which prevents that; sqrt_llvm has no such check.
function side_by_side(ys, steps)
    root = Base.sqrt_llvm
    h = END / steps
    half, sixth = h / 2, h / 6
    for step in 0:steps - 1
        t = step * h
        mid, last = t + half, t + h
        @inbounds @simd for i in eachindex(ys)
            y = ys[i]
            a = t * root(y)
            b = mid * root(y + half * a)
            c = mid * root(y + half * b)
            d = last * root(y + h * c)
            ys[i] = y + sixth * (a + 2 * (b + c) + d)
        end
    end
end

# Julia compiles a report together with the function it is given, before the clock starts.
function report_one(name, steps, solve)
    start = time_ns()
    y = solve(steps)
    ms = (time_ns() - start) / 1e6
    # Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    units = Int((y - 676) * 2.0^43)
    @printf("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place\n", name, steps, y, units)
    @printf(stderr, "One start value, %s, %d steps: %.3f ms\n", name, steps, ms)
end

function report_many(name, steps, solve)
    ys = [1 + i / 100 for i in 0:999]
    start = time_ns()
    solve(ys, steps)
    ms = (time_ns() - start) / 1e6
    total = foldl(+, ys)  # from left to right; sum adds in another order
    @printf("%d start values, %s, %d steps: sum of y(10) = %.6f\n", length(ys), name, steps, total)
    @printf(stderr, "%d start values, %s, %d steps: %.3f ms\n", length(ys), name, steps, ms)
end

report_one("general", 1000000, steps -> general(slope, steps))
report_one("written out", 1000000, steps -> written_out(1.0, steps))
report_one("extrapolation", 10, steps -> extrapolation(slope, steps))
report_many("one by one", 1000, one_by_one)
report_many("side by side", 1000, side_by_side)
