# Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Uses Nu's built-in `hash sha256`; `par-each` runs one job per first letter on all cores.
let hashes = [
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad"
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b"
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f"
]
let letters = (0..<26 | each {|i| 97 + $i | char --integer ($in) })

# Every password starting with `first`, as a list of {password, digest} for the ones that match.
def brute [first: string, letters: list<string>, hashes: list<string>] {
    mut found = []
    for b in $letters {
        for c in $letters {
            for d in $letters {
                for e in $letters {
                    let password = $"($first)($b)($c)($d)($e)"
                    let digest = ($password | hash sha256)
                    if $digest in $hashes {
                        $found = ($found | append {password: $password, digest: $digest})
                    }
                }
            }
        }
    }
    $found
}

let results = ($letters | par-each {|first| brute $first $letters $hashes } | flatten)

# Print in the task's hash order, not in the order the jobs finish.
for h in $hashes {
    for r in ($results | where digest == $h) {
        print $"($r.password) => ($r.digest)"
    }
}
