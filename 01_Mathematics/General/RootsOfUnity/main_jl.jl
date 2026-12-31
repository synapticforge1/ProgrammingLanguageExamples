# Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, n = 1 to 5, each value rounded to 14 significant digits with @sprintf %.14g, D74). See ATTRIBUTION.md.
using Printf

nthroots(n::Integer) = [ cospi(2k/n)+sinpi(2k/n)im for k = 0:n-1 ]

# %.14g, plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

for n in 1:5
    parts = String[]
    for (k, z) in enumerate(nthroots(n))
        r = abs(real(z)) < 1e-6 ? 0.0 : real(z)
        i = abs(imag(z)) < 1e-6 ? 0.0 : imag(z)
        if k == 1
            push!(parts, "1")
        elseif i == 0
            push!(parts, fmt(r))
        elseif r == 0
            push!(parts, fmt(i) * "i")
        else
            push!(parts, fmt(r) * " + " * fmt(i) * "i")
        end
    end
    println("[", join(parts, ", "), "]")
end
