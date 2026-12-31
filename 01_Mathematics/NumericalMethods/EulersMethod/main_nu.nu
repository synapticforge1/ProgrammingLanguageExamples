# Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# "%6.3f": three decimals, right-aligned in 6 columns
def fmt [x: float] {
    $x | into string --decimals 3 | fill --alignment right --width 6
}

def euler [f: closure, y0: float, a: float, b: float, h: float] {
    mut t = $a
    mut y = $y0
    while $t <= $b {
        print $"(fmt $t) (fmt $y)"
        $t = $t + $h
        $y = $y + $h * (do $f $t $y)
    }
}

def newtoncooling [time: float, temp: float] {
    -0.07 * ($temp - 20)
}

euler {|time, temp| newtoncooling $time $temp } 100.0 0.0 100.0 10.0
