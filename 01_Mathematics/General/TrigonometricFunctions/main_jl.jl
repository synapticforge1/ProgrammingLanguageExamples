# Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Each value is printed with @sprintf "%.14g" (D74): 14 significant digits.
using Printf

g14(x) = @sprintf("%.14g", x)

rad = π / 4
deg = 45.0

println("Sine: ", g14(sin(rad)), " ", g14(sin(deg2rad(deg))))
println("Cosine: ", g14(cos(rad)), " ", g14(cos(deg2rad(deg))))
println("Tangent: ", g14(tan(rad)), " ", g14(tan(deg2rad(deg))))
println("Arcsine: ", g14(asin(sin(rad))), " ", g14(rad2deg(asin(sin(rad)))))
println("Arccosine: ", g14(acos(cos(rad))), " ", g14(rad2deg(acos(cos(rad)))))
println("Arctangent: ", g14(atan(tan(rad))), " ", g14(rad2deg(atan(tan(rad)))))
