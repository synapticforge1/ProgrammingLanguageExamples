# Original example from this collection (not a Rosetta Code task): Beam moment
# Transliterated from main_py.py.
# The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
def mom [w: float, l: float] {
    $w * $l * $l / 8
}

def fixed [x: float] {
    $x | into string --decimals 6
}

for beam in [[100.0 10.0] [20.0 6.0] [12.5 4.0] [1.5 0.5]] {
    let w = $beam.0
    let l = $beam.1
    print $"w = (fixed $w), l = (fixed $l): moment = (fixed (mom $w $l))"
}
