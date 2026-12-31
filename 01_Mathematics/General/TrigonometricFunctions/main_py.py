# Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): each value is printed rounded to 14 significant digits (format .14g), because the last digits depend on the platform's math library.
from math import degrees, radians, sin, cos, tan, asin, acos, atan, pi

def g14(x):
    return format(x, ".14g")

if __name__=="__main__":
    rad, deg = pi/4, 45.0
    print("Sine:", g14(sin(rad)), g14(sin(radians(deg))))             # Sine: 0.70710678118655 0.70710678118655
    print("Cosine:", g14(cos(rad)), g14(cos(radians(deg))))           # Cosine: 0.70710678118655 0.70710678118655
    print("Tangent:", g14(tan(rad)), g14(tan(radians(deg))))          # Tangent: 1 1
    arcsine = asin(sin(rad))
    print("Arcsine:", g14(arcsine), g14(degrees(arcsine)))            # Arcsine: 0.78539816339745 45
    arccosine = acos(cos(rad))
    print("Arccosine:", g14(arccosine), g14(degrees(arccosine)))      # Arccosine: 0.78539816339745 45
    arctangent = atan(tan(rad))
    print("Arctangent:", g14(arctangent), g14(degrees(arctangent)))   # Arctangent: 0.78539816339745 45
