# Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
# Adapted from the Rosetta Code Nu solution (GFDL 1.3), updated for Nu 0.117 (`first` on an empty list yields nothing instead of an error, so the equal-prefix case is handled explicitly). See ATTRIBUTION.md.
def 'list lt' [b] {
  let a = $in
  let rest = ($a | zip $b | skip while { $in.0 == $in.1 })
  if ($rest | is-empty) {
    ($a | length) < ($b | length)
  } else {
    let p = ($rest | first)
    $p.0 < $p.1
  }
}

let lists = [
  [1 2 3 4 5]
  [1 2 1 5 2 2]
  [1 2 1 5 2]
  [1 2 1 5 2]
  [1 2 1 3 2]
  [1 2 0 4 4 0 0 0]
  [1 2 0 4 4 1 0 0]
]
for i in 0..<($lists | length) {
  let l = ($lists | get $i | each { into string } | str join ", ")
  print $"list($i + 1) : [($l)]"
}
print ""
for i in 0..<(($lists | length) - 1) {
  # a > b  <=>  b < a
  let gt = ($lists | get ($i + 1) | list lt ($lists | get $i))
  let s = if $gt { "True" } else { "False" }
  print $"list($i + 1) > list($i + 2) = ($s)"
}
