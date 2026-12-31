# Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def is-prime [n: int] {
    if $n < 2 { return false }
    if ($n mod 2) == 0 { return ($n == 2) }
    if ($n mod 3) == 0 { return ($n == 3) }
    mut d = 5
    while ($d * $d) <= $n {
        if ($n mod $d) == 0 { return false }
        $d += 2
        if ($n mod $d) == 0 { return false }
        $d += 4
    }
    true
}

def eligible-divisors [n: int] {
    mut divs = []
    if $n < 1 { return $divs }
    let k = if ($n mod 2) != 0 { 2 } else { 1 }
    mut i = $k + 1
    while ($i * $i) <= $n {
        if ($n mod $i) == 0 {
            $divs = ($divs | append $i)
            let j = $n // $i
            if $j != $i { $divs = ($divs | append $j) }
        }
        $i += $k
    }
    $divs | sort
}

print "Calmo numbers under 1,000:"
print "Number  Eligible divisors           Partial sums"
print "------------------------------------------------"
for i in 2..<1000 {
    let ed = (eligible-divisors $i)
    let edc = ($ed | length)
    if $edc != 0 and ($edc mod 3) == 0 {
        let sums = ($ed | chunks 3 | each {|c| $c | math sum })
        if ($sums | all {|s| is-prime $s }) {
            let num = ($i | into string | fill --alignment right --width 3)
            print $"($num)     [($ed | str join ', ')]  \t[($sums | str join ', ')]"
        }
    }
}
