# Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A complex number is a [real, imaginary] pair of floats, as Nu has no complex type.
def isint [re: float, im: float] {
    # nan is not equal to itself, and infinity has no finite floor
    # from 2^52 up every double is a whole number (and floor on nu converts to int)
    $im == 0 and $re == $re and ($re | math abs) < inf and (($re | math abs) >= 4503599627370496.0 or ($re | math floor) == $re)
}

def py [b: bool] { if $b { "True" } else { "False" } }

let list = [[1.0 0.0] [2.0 0.0] [3.0 0.0] [4.1 0.0] [3.0 4.0] [5.6 0.0]]
print $"[($list | each {|c| py (isint $c.0 $c.1) } | str join ', ')]"

print (py (isint 25.000000 0.0))
print (py (isint 24.999999 0.0))
print (py (isint 25.000100 0.0))
print (py (isint -2.1e120 0.0))
print (py (isint -5e-2 0.0))
print (py (isint nan 0.0))
print (py (isint inf 0.0))
print (py (isint 5.0 0.0))
print (py (isint 5.0 -5.0))
