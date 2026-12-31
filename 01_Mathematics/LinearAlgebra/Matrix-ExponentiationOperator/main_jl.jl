# Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data: Julia's built-in `^` on a matrix is the operator (the page shows only the one-line `[1 1 ; 1 0]^10`), and the loop and width-5 table are added. See ATTRIBUTION.md.
m = [3 2; 2 1]
for i in 0:10
    println()
    println("$i:")
    r = m^i
    for row in 1:size(r, 1)
        println(join([lpad(r[row, col], 5) for col in 1:size(r, 2)], " "))
    end
end
