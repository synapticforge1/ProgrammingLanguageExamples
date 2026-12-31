# Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def sqsum []: list<int> -> int {
  reduce -f 0 {|x res| $x * $x + $res }
}

print ([1 2 3 4 5] | sqsum)
print ([1 2 3 4 5] | each {|x| $x * $x } | math sum)
print ([1 2 3 4 5] | each {|x| $x ** 2 } | math sum)
print ([] | sqsum)
