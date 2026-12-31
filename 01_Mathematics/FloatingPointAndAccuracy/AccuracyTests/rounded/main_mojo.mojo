# Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
# Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# round() sends a half to the even neighbour, as in Python: 2.5 gives 2.0.
from std.math import floor, log10, trunc


def pow10(n: Int) -> Float64:
    return Float64(10.0) ** n


def sciround(value: Float64, sigfigs: Int) -> Float64:
    if value == 0:
        return 0.0
    var sign = -1.0 if value < 0 else 1.0
    var abs_value = abs(value)
    var exponent = Int(floor(log10(abs_value) + 1))
    var sigfigp1 = Int(trunc(abs_value * pow10(sigfigs - exponent + 1))) - Int(
        trunc(abs_value * pow10(sigfigs - exponent))
    ) * 10
    var sigfig = Int(trunc(abs_value * pow10(sigfigs - exponent))) - Int(
        trunc(abs_value * pow10(sigfigs - exponent - 1))
    ) * 10
    var wholenumber: Float64
    if sigfigp1 == 5 and sigfig % 2 == 0:
        wholenumber = floor(abs_value * pow10(sigfigs - exponent))
    else:
        wholenumber = round(abs_value * pow10(sigfigs - exponent))
    return sign * wholenumber / pow10(sigfigs - exponent)


def main():
    var digt = 10
    var numerators: List[Int] = [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006,
    ]
    for num in numerators:
        print(sciround(Float64(num) / 9.0, digt))
        if num <= 18:
            print(sciround(Float64(num) / 7.0, digt))
