# Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using LinearAlgebra
fullI5 = Matrix{Int}(I, 5, 5)
print("\nIdentity_Matrix_n5: \n\n")
for i in 1:5
    println("[", join(fullI5[i, :], ", "), "]")
end
