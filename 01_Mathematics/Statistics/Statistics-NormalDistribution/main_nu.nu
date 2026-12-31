# Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
# Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
# Nine decimals (D74): later ones depend on the order of the additions and on the math library.
# Native support: none (random float is uniform).
const PI = 3.141592653589793

def normal_values [mean: float, stddev: float, size: int] {
    # the uniform values are never 0, so the logarithm is safe
    generate {|state|
        let next = $state * 48271 mod 2147483647
        {out: ($next / 2147483647), next: $next}
    } 1
    | first ($size + $size mod 2)
    | chunks 2
    | each {|u|
        let r = $stddev * (-2 * ($u.0 | math ln) | math sqrt)
        let angle = 2 * $PI * $u.1
        [($mean + $r * ($angle | math cos)) ($mean + $r * ($angle | math sin))]
    }
    | flatten
    | first $size
}

let size = 100000
let data = (normal_values 50.0 4.0 $size)

let mn = ($data | math avg)
let sd = ($data | math stddev)
let min_val = ($data | math min)
let max_val = ($data | math max)
def fixed [decimals: int] { into string --decimals $decimals }
print $"Sample mean = ($mn | fixed 9); Stddev = ($sd | fixed 9); max = ($max_val | fixed 9); min = ($min_val | fixed 9) for ($size) values"

# Histogram calculation
let bin_count = 50
let bin_width = ($max_val - $min_val) / $bin_count
mut bins = (0..<$bin_count | each { 0 })
for value in $data {
    let bin_index = ([(($value - $min_val) / $bin_width | into int) ($bin_count - 1)] | math min) # the largest value lies on the last edge
    $bins = ($bins | update $bin_index (($bins | get $bin_index) + 1))
}

print "Histogram data:"
for bin in ($bins | enumerate) {
    let bin_start = $min_val + $bin.index * $bin_width
    let bin_end = $bin_start + $bin_width
    print $"Bin ($bin.index + 1): [($bin_start | fixed 2), ($bin_end | fixed 2)] Count: ($bin.item)"
}
