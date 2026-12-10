# Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def main [] {
    let groups = [
        "A: 1 2 3"
        "A: 1 B 2; B: 3 4"
        "A: 1 D D; D: 6 7 8"
        "A: 1 B C; B: 3 4; C: 5 B"
    ]
    for group in $groups {
        print $"Intersecting Number Wheel group:\n  ($group)"
        mut wheel = {}
        mut first = ""
        for w in ($group | split row ";") {
            let parts = ($w | str trim | split row " ")
            let name = ($parts | first | str replace ":" "")
            $wheel = ($wheel | insert $name ($parts | skip 1))
            if $first == "" { $first = $name }
        }
        mut gen = []
        for _ in 0..<20 {
            mut name = $first
            mut found = ""
            while $found == "" {
                let vals = ($wheel | get $name)
                let nxt = ($vals | first)
                $wheel = ($wheel | update $name ($vals | skip 1 | append $nxt))
                if ($nxt =~ '^[0-9]') {
                    $found = $nxt
                } else {
                    $name = $nxt
                }
            }
            $gen = ($gen | append $found)
        }
        print $"  Generates:\n    ($gen | str join ' ') ...\n"
    }
}
