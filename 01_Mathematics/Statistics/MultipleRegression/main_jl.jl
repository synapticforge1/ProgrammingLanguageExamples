# Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
using Printf

x = [1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83]
y = [52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46]
X = [x.^0 x.^1 x.^2];
b = X \ y
println("[", join([@sprintf("%.4f", v) for v in b], " "), "]")
