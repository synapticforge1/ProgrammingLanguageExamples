# Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
def Y [f] {
  {|x| do $f {|y| do (do $x $x) $y } } | do $in $in
}

let factorial = Y {|rec|
  {|n| if $n < 2 { 1 } else { (do $rec ($n - 1)) * $n } }
}

let fibonacci = Y {|rec|
  {|n| if $n < 3 { 1 } else { (do $rec ($n - 1)) + (do $rec ($n - 2)) } }
}

print $"Factorial\(1..10)   : (1..10 | each {|i| do $factorial $i } | str join '  ')"
print $"Fibonacci\(1..10)   : (1..10 | each {|i| do $fibonacci $i } | str join '  ')"
