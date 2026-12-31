# Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
function print_matrix(label, m)
    println(label, ":")
    for r in eachrow(m)
        println("  [", join(r, ", "), "]")
    end
    println()
end

a = [1 2 3 ; 4 5 6 ; 7 8 9]  # a 3x3 matrix
print_matrix("Original", a)

print_matrix("Transposed", a')  # note the quote
