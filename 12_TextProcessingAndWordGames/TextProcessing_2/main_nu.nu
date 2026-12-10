# Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
mut count = 0
mut invalid = 0
mut all_good = 0
mut order = []
mut seen = {}
for line in (open --raw rsc/readings.txt | lines) {
    $count += 1
    let fields = ($line | str trim | split row -r '\s+')
    if (($fields | length) == 49) {
        let date = ($fields | first)
        if ($date in $seen) {
            $seen = ($seen | update $date ($seen | get $date | $in + 1))
        } else {
            $seen = ($seen | insert $date 1)
            $order = ($order | append $date)
        }
        let good = ($fields | skip 1 | enumerate | where {|e| ($e.index mod 2) == 1 and (($e.item | into int) >= 1) } | length)
        if $good == 24 { $all_good += 1 }
    } else {
        $invalid += 1
    }
}
print "File = rsc/readings.txt"
print "\nDuplicated dates:"
for d in $order {
    let n = ($seen | get $d)
    if $n > 1 { print $"  ($d) \(($n) times\)" }
}
print $"\nTotal number of records   : ($count)"
print $"Number of invalid records : ($invalid) \(($invalid / $count * 100.0 | math round --precision 2 | into string --decimals 2)%\)"
print $"Number which are all good : ($all_good) \(($all_good / $count * 100.0 | math round --precision 2 | into string --decimals 2)%\)"
