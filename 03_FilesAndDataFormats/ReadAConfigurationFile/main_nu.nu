# Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A record keeps insertion order, like the Python dict.
mut cfg = {"Needs Peeling": "true"}

for raw in (open --raw rsc/rosetta.conf | lines) {
    let line = ($raw | str trim)
    if ($line | is-empty) or ($line | str starts-with "#") or ($line | str starts-with ";") { continue }

    let space = ($line | str index-of " ")
    let key = if $space < 0 { $line } else { $line | str substring 0..<$space }
    let value = if $space < 0 { "" } else { $line | str substring ($space + 1).. }
    if $key == "FULLNAME" {
        $cfg = ($cfg | upsert "Full Name" $value)
    } else if $key == "FAVOURITEFRUIT" {
        $cfg = ($cfg | upsert "Favorite Fruit" $value)
    } else if $key == "NEEDSPEELING" {
        $cfg = ($cfg | upsert "Needs Peeling" $value)
    } else if $key == "SEEDSREMOVED" {
        $cfg = ($cfg | upsert "Seeds Removed" $value)
    } else if $key == "OTHERFAMILY" {
        let items = ($value | split row "," | each {|s| $"'($s | str trim)'" } | str join ", ")
        $cfg = ($cfg | upsert "Other Family" $"[($items)]")
    } else {
        print $"Encountered unexpected key ($key)=($value)"
    }
}

for key in ($cfg | columns) {
    print $"($key):"
    print ($cfg | get $key)
    print ""
}
