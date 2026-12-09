# Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def toks [s: string] {
  if ($s | str contains " ") { $s | split row " " | where { $in != "" } } else { $s | split chars }
}

def order-disjoint [data: list<string>, items: list<string>] {
  mut d = $data
  mut used = ($data | each { false })
  mut idx = []
  for it in $items {
    for j in 0..<($data | length) {
      if (not ($used | get $j)) and (($data | get $j) == $it) {
        $used = ($used | update $j true)
        $idx = ($idx | append $j)
        break
      }
    }
  }
  let sorted = ($idx | sort)
  for p in 0..<($sorted | length) {
    $d = ($d | update ($sorted | get $p) ($items | get $p))
  }
  $d
}

let cases = [
  ["the cat sat on the mat" "mat cat"] ["the cat sat on the mat" "cat mat"]
  ["ABCABCABC" "CACA"] ["ABCABDABE" "EADA"] ["AB" "B"] ["AB" "BA"] ["ABBA" "BA"]
  ["" ""] ["A" "A"] ["AB" ""] ["ABBA" "AB"] ["ABAB" "AB"] ["ABAB" "BABA"]
  ["ABCCBA" "ACAC"] ["ABCCBA" "CACA"]
]
for c in $cases {
  let d = (toks ($c | get 0))
  let it = (toks ($c | get 1))
  let a = ("'" + ($d | str join " ") + "'" | fill -w 24)
  let b = ("'" + ($it | str join " ") + "'" | fill -w 9)
  let r = (order-disjoint $d $it)
  print $"Data M: ($a) Order N: ($b) -> M' '($r | str join ' ')'"
}
