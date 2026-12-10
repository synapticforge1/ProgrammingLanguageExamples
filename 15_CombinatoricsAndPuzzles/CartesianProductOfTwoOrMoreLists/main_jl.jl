# Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.

# Iterators.product varies its first list fastest, so the lists are reversed to make the last list vary fastest
# and each tuple is reversed back.
cartesian(lists) = [reverse(collect(t)) for t in vec(collect(Iterators.product(reverse(lists)...)))]

show_list(l) = "[" * join(l, ", ") * "]"

cases = [
    [[1, 2], [3, 4]],
    [[3, 4], [1, 2]],
    [[1, 2], Int[]],
    [Int[], [1, 2]],
    [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
    [[1, 2, 3], [30], [500, 100]],
    [[1, 2, 3], Int[], [500, 100]],
]
for c in cases
    println(join(show_list.(c), " x "))
    println("[", join(show_list.(cartesian(c)), ", "), "]")
    println()
end
