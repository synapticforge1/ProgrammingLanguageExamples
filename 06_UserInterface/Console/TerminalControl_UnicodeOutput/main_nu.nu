# Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
let names = ["LC_ALL" "LC_CTYPE" "LANG"]
let set = ($names | each {|n| $env | get -o $n | default "" } | where {|v| $v != "" })
let loc = (if ($set | is-empty) { "" } else { $set | first })
if not ($loc | str uppercase | str contains "UTF") {
    print -e "Unicode support is not announced by the locale."
}
print "\u{25b3}"
