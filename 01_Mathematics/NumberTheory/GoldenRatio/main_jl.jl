# Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (only the Float64 run; phi and the error printed with @sprintf %.14g, 14 significant digits, D74). See ATTRIBUTION.md.
using Printf

function iterate_phi(limit::T) where T <: Real
    phi, oldphi, iters = one(limit), one(limit), 0
    while true
        phi = 1 + 1 / oldphi
        iters += 1
        abs(phi - oldphi) <= limit && break
        oldphi = phi
    end
    println("Final value of phi : ", @sprintf("%.14g", phi))
    println("Number of iterations : $iters")
    println("Error (approx) : ", @sprintf("%.14g", phi - (1 + sqrt(T(5))) / 2))
end

iterate_phi(1 / 10^5)
