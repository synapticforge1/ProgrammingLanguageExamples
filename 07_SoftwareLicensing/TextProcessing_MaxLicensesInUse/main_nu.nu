# Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
mut out = 0
mut max_out = -1
mut max_times = []
for job in (open --raw rsc/mlijobs.txt | lines) {
    $out += (if ($job | str contains "OUT") { 1 } else { -1 })
    if $out > $max_out {
        $max_out = $out
        $max_times = []
    }
    if $out == $max_out {
        $max_times = ($max_times | append ($job | str trim | split row -r '\s+' | get 3))
    }
}
print $"Maximum simultaneous license use is ($max_out) at the following times:"
print ("  " + ($max_times | str join "\n  "))
