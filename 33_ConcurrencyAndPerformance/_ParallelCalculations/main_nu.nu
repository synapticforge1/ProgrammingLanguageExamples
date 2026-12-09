# Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
# Written for this collection from the task description (Rosetta Code has no Nu solution; the Python version's algorithm, par-each). Task text: GFDL 1.3. See ATTRIBUTION.md.

def lowest_factor [n: int, start: int] {
    if ($n mod 2) == 0 { return 2 }
    let search_max = ($n | into float | math sqrt | math floor | into int) + 1
    mut i = $start
    while $i < $search_max {
        if ($n mod $i) == 0 { return $i }
        $i += 2
    }
    $n
}

def prime_factors [n: int, lowest: int] {
    mut n = $n
    mut lowest = $lowest
    mut pf = []
    while $n > 1 {
        $pf = ($pf | append $lowest)
        $n = $n // $lowest
        $lowest = (lowest_factor $n ([$lowest 3] | math max))
    }
    $pf
}

let numbers = [
    112272537195293
    112582718962171
    112272537095293
    115280098190773
    115797840077099
    1099726829285419
]

# par-each runs the closures on several threads; --keep-order returns results in input order.
let lowest = ($numbers | par-each --keep-order {|n| lowest_factor $n 3 })

print "For these numbers:"
for n in $numbers { print $n }

mut best = 0
for i in 1..<($numbers | length) {
    let l = ($lowest | get $i)
    let b = ($lowest | get $best)
    if $l > $b or ($l == $b and ($numbers | get $i) > ($numbers | get $best)) { $best = $i }
}

let number = ($numbers | get $best)
let factors = (prime_factors $number ($lowest | get $best)) | str join ", "
print $"The one with the largest minimum prime factor is ($number):"
print $"All its prime factors in order are: [($factors)]"
