# Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its tuple return.
function addsub(x, y)
  return x + y, x - y
end

sum, difference = addsub(33, 12)
println("33 + 12 = ", sum)
println("33 - 12 = ", difference)
