# Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 differs from main_py.py: a function type is a trait, so it cannot be a struct field or a List element, and
# a runtime list of functions zipped with another is not expressible. Functions are passed as compile-time parameters
# instead (the generic sin/cos/asin/acos get thin Float64 wrappers first):
# compose[g, f] is a function (x -> g(f(x))) built at compile time, and the three pairs are written out
# rather than zipped. Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done
# by hand: scale by a power of ten so 14 digits stay before the point, round half even, scale back.
from std.math import sin, cos, asin, acos, pow, log10, floor


# compose (<<<) :: (b -> c) -> (a -> b) -> a -> c   (right to left)
def compose[g: def(Float64) thin -> Float64, f: def(Float64) thin -> Float64](x: Float64) -> Float64:
    return g(f(x))


def sin64(x: Float64) -> Float64:
    return sin(x)


def cos64(x: Float64) -> Float64:
    return cos(x)


def asin64(x: Float64) -> Float64:
    return asin(x)


def acos64(x: Float64) -> Float64:
    return acos(x)


def cube(x: Float64) -> Float64:
    return pow(x, 3.0)


def cube_root(x: Float64) -> Float64:
    return pow(x, 1.0 / 3.0)


def round14(x: Float64) -> Float64:
    if x == 0.0:
        return x
    var a = x if x > 0.0 else -x
    var e = Int(floor(log10(a)))
    var p = 13 - e  # power of ten that leaves 14 digits before the point
    var s: Float64
    if p >= 0:
        s = a * pow(10.0, Float64(p))
    else:
        s = a / pow(10.0, Float64(-p))
    var fl = floor(s)
    var d = s - fl
    var r = fl
    if d > 0.5 or (d == 0.5 and Int(fl) % 2 == 1):
        r = fl + 1.0
    var out = r / pow(10.0, Float64(p)) if p >= 0 else r * pow(10.0, Float64(-p))
    return out if x > 0.0 else -out


def main() raises:
    var res: List[Float64] = []
    res.append(round14(compose[sin64, asin64](0.5)))
    res.append(round14(compose[cos64, acos64](0.5)))
    res.append(round14(compose[cube, cube_root](0.5)))
    print(res)
