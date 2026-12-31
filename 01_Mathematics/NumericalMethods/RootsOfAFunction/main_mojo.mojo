# Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def f(x: Float64) -> Float64:
    return x * x * x - 3 * x * x + 2 * x


# x with six decimals and an exponent of at least two digits, like Python's {x:e} (Mojo has no format spec)
def exp(x: Float64) -> String:
    var m = abs(x)
    var e = 0
    while m >= 10.0:
        m /= 10.0
        e += 1
    while m > 0.0 and m < 1.0:
        m *= 10.0
        e -= 1
    var digits = Int(round(m * 1000000.0))
    if digits >= 10000000:  # 9.9999996 rounds up to 10
        digits = 1000000
        e += 1
    var fraction = String(digits % 1000000)
    while fraction.byte_length() < 6:
        fraction = "0" + fraction
    var sign = "-" if x < 0.0 else ""
    var ex = String(abs(e))
    if ex.byte_length() < 2:
        ex = "0" + ex
    return sign + String(digits // 1000000) + "." + fraction + "e" + ("-" if e < 0 else "+") + ex


def main():
    var step = 0.001  # Smaller step values produce more accurate and precise results
    var start = -1.0
    var stop = 3.0

    var sign = f(start) > 0

    var x = start
    while x <= stop:
        var value = f(x)

        if value == 0:
            # We hit a root
            print("Root found at", exp(x))
        elif (value > 0) != sign:
            # We passed a root
            print("Root found near", exp(x))

        # Update our sign
        sign = value > 0

        x += step
