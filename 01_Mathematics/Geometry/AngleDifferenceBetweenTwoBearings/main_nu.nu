# Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def delta-bearing [b1: float, b2: float] {
    let r = (($b2 - $b1) mod 360.0)
    if $r < -180.0 { $r + 360.0 } else if $r >= 180.0 { $r - 360.0 } else { $r }
}

def fmt [x: float] {
    ($x | into string --decimals 11 | fill --alignment right --width 19)
}

let data = [
    [20.0 45.0] [-45.0 45.0] [-85.0 90.0] [-95.0 90.0] [-45.0 125.0] [-45.0 145.0]
    [29.4803 -88.6381] [-78.3251 -159.036]
    [-70099.74233810938 29840.67437876723]
    [-165313.6666297357 33693.9894517456]
    [1174.8380510598456 -154146.66490124757]
    [60175.77306795546 42213.07192354373]
]
print ".-------- b1 --------.-------- b2 --------.-------- db --------."
for d in $data {
    print $"| (fmt $d.0)| (fmt $d.1)| (fmt (delta-bearing $d.0 $d.1))|"
}
