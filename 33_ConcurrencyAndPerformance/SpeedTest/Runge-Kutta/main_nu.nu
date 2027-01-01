# Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
# A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
# extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
# The results go to stdout, the times to stderr.

const END = 10.0

# The textbook form: works for any slope function and keeps every point. `generate` hands each new point to the next step;
# adding the points to a list with `++=` would copy the whole list every time.
def general [f: closure, steps: int] {
    let h = $END / $steps
    let ys = 0..<$steps | generate {|i, y = 1.0|
        let t = $i * $h
        let k1 = $h * (do $f $t $y)
        let k2 = $h * (do $f ($t + $h / 2) ($y + $k1 / 2))
        let k3 = $h * (do $f ($t + $h / 2) ($y + $k2 / 2))
        let k4 = $h * (do $f ($t + $h) ($y + $k3))
        let next = $y + ($k1 + 2 * $k2 + 2 * $k3 + $k4) / 6
        {out: $next, next: $next}
    }
    $ys | last
}

# The same method with the slope written into the loop, and only the last point kept.
def written-out [start: float, steps: int] {
    let h = $END / $steps
    let half = $h / 2
    let sixth = $h / 6
    mut y = $start
    for i in 0..<$steps {
        let t = $i * $h
        let mid = $t + $half
        let a = $t * ($y | math sqrt)
        let b = $mid * ($y + $half * $a | math sqrt)
        let c = $mid * ($y + $half * $b | math sqrt)
        let d = ($t + $h) * ($y + $h * $c | math sqrt)
        $y = $y + $sixth * ($a + 2 * ($b + $c) + $d)
    }
    $y
}

# Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
def extrapolation [f: closure, steps: int] {
    let h = $END / $steps
    mut y = 1.0
    for i in 0..<$steps {
        let t = $i * $h
        let first = do $f $t $y
        mut table = []
        for k in 0..6 {
            let parts = 2 * ($k + 1)
            let part = $h / $parts
            mut before = $y
            mut now = $y + $part * $first
            for s in 1..<$parts {
                let next = $before + 2 * $part * (do $f ($t + $s * $part) $now)
                $before = $now
                $now = $next
            }
            # Each entry of the new table comes from the entry after it, so the table is built from its end.
            let last = ($before + $now + $part * (do $f ($t + $h) $now)) / 2
            mut entries = [$last]
            for old in ($table | enumerate | reverse) {
                let ratio = $parts / (2 * ($old.index + 1))
                let after = $entries | first
                $entries = [($after + ($after - $old.item) / ($ratio * $ratio - 1)) ...$entries]
            }
            $table = $entries
        }
        $y = $table | first
    }
    $y
}

# Finishes one start value before it begins the next.
def one-by-one [ys: list<float>, steps: int] {
    $ys | each {|y| written-out $y $steps }
}

# Takes every start value one step further, then does the next step.
def side-by-side [start: list<float>, steps: int] {
    let h = $END / $steps
    let half = $h / 2
    let sixth = $h / 6
    mut ys = $start
    for step in 0..<$steps {
        let t = $step * $h
        let mid = $t + $half
        let end = $t + $h
        $ys = $ys | each {|y|
            let a = $t * ($y | math sqrt)
            let b = $mid * ($y + $half * $a | math sqrt)
            let c = $mid * ($y + $half * $b | math sqrt)
            let d = $end * ($y + $h * $c | math sqrt)
            $y + $sixth * ($a + 2 * ($b + $c) + $d)
        }
    }
    $ys
}

def report-one [name: string, steps: int, solve: closure] {
    let start = date now
    let y = do $solve $steps
    let ms = ((date now) - $start) / 1ms
    let title = $"One start value, ($name), ($steps) steps"
    # Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    let units = ($y - 676) * 2 ** 43 | into int
    print $"($title): y\(10) = ($y | into string --decimals 6), off by ($units) units in the last place"
    print --stderr $"($title): ($ms) ms"
}

def report-many [name: string, steps: int, solve: closure] {
    let ys = 0..999 | each {|i| 1 + $i / 100 }
    let start = date now
    let ends = do $solve $ys $steps
    let ms = ((date now) - $start) / 1ms
    let title = $"($ys | length) start values, ($name), ($steps) steps"
    let total = $ends | reduce {|y, sum| $sum + $y }
    print $"($title): sum of y\(10) = ($total | into string --decimals 6)"
    print --stderr $"($title): ($ms) ms"
}

let slope = {|t, y| $t * ($y | math sqrt) }
report-one "general" 1000000 {|steps| general $slope $steps }
report-one "written out" 1000000 {|steps| written-out 1.0 $steps }
report-one "extrapolation" 10 {|steps| extrapolation $slope $steps }
report-many "one by one" 1000 {|ys, steps| one-by-one $ys $steps }
report-many "side by side" 1000 {|ys, steps| side-by-side $ys $steps }
