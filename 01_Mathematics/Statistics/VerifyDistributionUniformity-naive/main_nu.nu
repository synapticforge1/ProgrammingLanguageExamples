# Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
const M = 2147483647

# Note (Nu 0.118): a closure cannot change a `mut` variable, and `do` drops changes to `$env` unless it has `--env`,
# so the state is an environment variable and the generator runs with `do --env`.
$env.STATE = 1

def --env dice5 []: nothing -> int {
    $env.STATE = $env.STATE * 48271 mod $M
    1 + $env.STATE * 5 // $M
}

def --env check_dist [gen: closure, n_repeats: int, tolerance: float = 0.5] {
    mut occurs = {}
    for _ in 1..$n_repeats {
        let d = (do --env $gen | into string)
        $occurs = ($occurs | upsert $d (($occurs | get --optional $d | default 0) + 1))
    }

    let expected = $n_repeats // ($occurs | columns | length)
    let max_error = ($expected * $tolerance / 100.0 | into int)
    print $"Repetitions = ($n_repeats), Expected = ($expected)"
    print $"Tolerance = ($tolerance)%, Max Error = ($max_error)\n"
    print "Integer   Occurrences   Error  Acceptable"
    mut all_acceptable = true
    for k in ($occurs | columns | sort) {
        let v = ($occurs | get $k)
        let error = ($v - $expected | math abs)
        let acceptable = if $error <= $max_error { "Yes" } else { "No" }
        if $acceptable == "No" { $all_acceptable = false }
        let count = ($v | fill --alignment right --width 5)
        print $"  ($k)        ($count)      ($error | fill --alignment right --width 5)     ($acceptable)"
    }

    print $"\nAcceptable overall: (if $all_acceptable { 'Yes' } else { 'No' })"
}

check_dist { dice5 } 1000000
print ""
check_dist { dice5 } 100000
