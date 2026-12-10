# Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Returns n when every character of the word is used exactly n times, else 0
def isogram-level [word: string] {
  let counts = ($word | str downcase | split chars | uniq -c | get count)
  if ($counts | is-empty) { 0 } else if ($counts | all {|c| $c == $counts.0 }) { $counts.0 } else { 0 }
}

def py-list [words: list<string>] {
  "[" + ($words | each {|w| $"'($w)'" } | str join ", ") + "]"
}

let entries = (open 'rsc/unixdict.txt' | lines | each {|l| $l | str trim } | where {|w| $w != "" }
  | each {|w| { word: $w, n: (isogram-level $w), len: ($w | str length), neglen: (0 - ($w | str length)) } }
  | where n > 0)

# Within a group: longest first (via the negated length), then alphabetical
let groups = ($entries | sort-by neglen word | group-by --to-table n | sort-by -r {|g| $g.n | into int })

for g in ($groups | where {|g| ($g.n | into int) > 1 }) {
  print $"\(($g.items | length)\) ($g.n)-isograms: (py-list ($g.items | get word))"
}

let large = ($entries | where n == 1 and len > 10 | sort-by neglen word | get word)
print $"\n\(($large | length)\) heterograms with more than 10 chars:"
print (py-list $large)
