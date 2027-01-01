# Original example from this collection (not a Rosetta Code task): Beam moment
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
# Mojo has no "%.6f" formatter: fixed6 rounds the value to whole millionths and places the point.


def fixed6(x: Float64) -> String:
    var n = Int(round(x * 1000000.0))
    var frac = String(n % 1000000)
    while frac.byte_length() < 6:
        frac = "0" + frac
    return String(n // 1000000) + "." + frac


def mom(w: Float64, l: Float64) -> Float64:
    return w * l * l / 8


def main():
    var beams: List[Tuple[Float64, Float64]] = [(100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5)]
    for beam in beams:
        var w = beam[0]
        var l = beam[1]
        print("w = " + fixed6(w) + ", l = " + fixed6(l) + ": moment = " + fixed6(mom(w, l)))
