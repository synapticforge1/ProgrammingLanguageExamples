# Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the shared test data (no Memoize package: standard library only). See ATTRIBUTION.md.
function sudan(n, x, y)
   return n == 0 ? x + y : y == 0 ? x : sudan(n - 1, sudan(n, x, y - 1), sudan(n, x, y - 1) + y)
end

println("F(1,3,3) =  ", sudan(1, 3, 3))
