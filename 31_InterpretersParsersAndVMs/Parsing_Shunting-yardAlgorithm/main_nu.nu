# Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let ops = {
  "^": {prec: 4, assoc: "R"},
  "*": {prec: 3, assoc: "L"},
  "/": {prec: 3, assoc: "L"},
  "+": {prec: 2, assoc: "L"},
  "-": {prec: 2, assoc: "L"},
  "(": {prec: 9, assoc: "L"},
  ")": {prec: 0, assoc: "L"},
}

let infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"
print $"For infix expression: '($infix)'\n"

mut outq = []
mut stack = []
# the steps: token, action, RPN output, operator stack, notes
mut table = [["TOKEN" "ACTION" "RPN OUTPUT" "OP STACK" "NOTES"]]

for tok in ($infix | split row " ") {
  if not ($tok in ($ops | columns)) {
    $outq = ($outq | append $tok)
    $table = ($table | append [[$tok "Add number to output" ($outq | str join " ") ($stack | str join " ") ""]])
  } else {
    let p1 = ($ops | get $tok | get prec)
    let a1 = ($ops | get $tok | get assoc)
    mut v = $tok
    mut note = "Pop ops from stack to output"
    while not ($stack | is-empty) {
      let t2 = ($stack | last)
      let p2 = ($ops | get $t2 | get prec)
      if (($a1 == "L" and $p1 <= $p2) or ($a1 == "R" and $p1 < $p2)) and ($tok == ")" or $t2 != "(") {
        $stack = ($stack | drop 1)
        if $t2 != "(" {
          $outq = ($outq | append $t2)
          $table = ($table | append [[$v "(Pop op)" ($outq | str join " ") ($stack | str join " ") $note]])
          $v = ""
          $note = ""
        } else {
          $table = ($table | append [[$v '(Pop & discard "(")' ($outq | str join " ") ($stack | str join " ") $note]])
          break
        }
      } else {
        break
      }
    }
    if $tok != ")" {
      $stack = ($stack | append $tok)
      $table = ($table | append [[$v "Push op token to stack" ($outq | str join " ") ($stack | str join " ") ""]])
    } else {
      $table = ($table | append [[$v 'Discard ")"' ($outq | str join " ") ($stack | str join " ") ""]])
    }
  }
}
mut note = "Drain stack to output"
while not ($stack | is-empty) {
  let t2 = ($stack | last)
  $stack = ($stack | drop 1)
  $outq = ($outq | append $t2)
  $table = ($table | append [["" "(Pop op)" ($outq | str join " ") ($stack | str join " ") $note]])
  $note = ""
}

let tbl = $table
let widths = (0..4 | each {|i| $tbl | each {|r| $r | get $i | str length} | math max })
let head = ($tbl | first | enumerate | each {|it|
  let pad = ($widths | get $it.index) - ($it.item | str length)
  let left = $pad // 2
  ("" | fill -w $left) + $it.item + ("" | fill -w ($pad - $left))
})
print ($head | str join " ")
for r in ($tbl | skip 1) {
  print ($r | enumerate | each {|it| $it.item | fill -a left -w ($widths | get $it.index) } | str join " ")
}
print $"\n The final output RPN is: '($outq | str join ' ')'"
