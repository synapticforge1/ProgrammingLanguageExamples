# Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py timed with timeit; times go to stderr). See ATTRIBUTION.md.
# Changed (D102): the time is printed in the same form as in the other languages.
let reps = 100

def nothing [] { null }

def identity [x: int] { $x }

def qsort [l: list<int>] {
    if ($l | length) > 1 {
        let p = ($l | first)
        let rest = ($l | skip 1)
        (qsort ($rest | where {|y| $y < $p})) ++ [$p] ++ (qsort ($rest | where {|y| $y >= $p}))
    } else {
        $l
    }
}

def range [n: int] {
    if $n == 0 { [] } else { 0..<$n | each {|i| $i } }
}

def show [v: list<int>] { "[" + ($v | str join ", ") + "]" }

# microseconds per call
def per-call [d: duration] { $d / 1us / $reps | math round --precision 4 }

print "nothing() -> none"
let d = (timeit { for _ in 1..$reps { nothing } })
print -e $"nothing\(\) takes (per-call $d) microseconds per call"
print $"identity\(1) -> (identity 1)"
let d = (timeit { for _ in 1..$reps { identity 1 } })
print -e $"identity\(1) takes (per-call $d) microseconds per call"
print $"pow\(2, 30) -> (2 ** 30)"
let d = (timeit { for _ in 1..$reps { 2 ** 30 } })
print -e $"pow\(2, 30) takes (per-call $d) microseconds per call"
for n in 0..9 {
    print $"qsort\(range\(($n))) -> (show (qsort (range $n)))"
    let d = (timeit { for _ in 1..$reps { qsort (range $n) } })
    print -e $"qsort\(range\(($n))) takes (per-call $d) microseconds per call"
}
