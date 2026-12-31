# Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out. euler collects each value before its step, so the first line is the starting temperature (the original collected it after).
using Printf

euler(f::Function, T::Number, t0::Int, t1::Int, h::Int) = collect(begin y = T; T += h * f(T); y end for t in t0:h:t1)

# prints the table for h = 10 sec
let h = 10, t = 0
    for T in euler(y -> -0.07 * (y - 20.0), 100.0, 0, 100, h)
        @printf("%6.3f %6.3f\n", t, T)
        t += h
    end
end
