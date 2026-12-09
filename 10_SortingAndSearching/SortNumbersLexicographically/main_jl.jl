# Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
lexorderedsequence(n) = sort(collect(n > 0 ? (1:n) : n:1), lt=(a,b) -> string(a) < string(b))

println("In lexicographical order:\n")
for i in [0, 5, 13, 21, -22]
    println(lpad(i, 3), ": [", join(lexorderedsequence(i), ", "), "]")
end
