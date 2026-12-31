# Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def deranged [a: list<string>, b: list<string>] {
  $a | zip $b | all { |p| $p.0 != $p.1 }
}

# Longest deranged anagram pair: try the word lengths from the longest down.
def find-pair [words: list<string>] {
  let by_len = $words | group-by { str length } | transpose len ws | update len { into int } | sort-by len --reverse
  for row in $by_len {
    let groups = $row.ws | group-by { split chars | sort | str join } | values | where { ($in | length) > 1 }
    for g in $groups {
      let n = $g | length
      for i in 0..<$n {
        for j in ($i + 1)..<$n {
          if (deranged ($g | get $i | split chars) ($g | get $j | split chars)) {
            return [($g | get $i) ($g | get $j)]
          }
        }
      }
    }
  }
  []
}

let words = open rsc/unixdict.txt | lines | where { |w| ($w | str length) > 0 }
let pair = find-pair $words
if ($pair | is-empty) {
  print "No deranged anagrams were found"
} else {
  print ($pair | str join " ")
}
