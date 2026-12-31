# Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (the four matrices of main_py.py) and its output format. The RC `perm` is kept; `permutations` (from Combinatorics, not in the standard library) is written here, and the determinant is the sum over the same permutations with the sign of each (LinearAlgebra's det is an LU and not exact for these integers). See ATTRIBUTION.md.
function permutations(v)
  length(v) <= 1 && return [copy(v)]
  out = Vector{Vector{Int}}()
  for i in eachindex(v)
    rest = v[[j for j in eachindex(v) if j != i]]
    for p in permutations(rest)
      push!(out, vcat(v[i], p))
    end
  end
  out
end

# sign of a permutation: -1 for an odd number of inversions
sgn(σ) = iseven(sum(σ[i] > σ[j] for i in 1:length(σ) for j in i+1:length(σ); init=0)) ? 1 : -1

function perm(A)
  m, n = size(A)
  if m != n; throw(ArgumentError("permanent is for square matrices only")); end
  sum(σ -> prod(i -> A[i,σ[i]], 1:n), permutations(collect(1:n)))
end

function detm(A)
  m, n = size(A)
  sum(σ -> sgn(σ) * prod(i -> A[i,σ[i]], 1:n), permutations(collect(1:n)))
end

matrices = [
  [1.0;;],
  [1.0 2.0; 3.0 4.0],
  [2.0 9.0 4.0; 7.0 5.0 3.0; 6.0 1.0 8.0],
  [1.0 2.0 3.0 4.0; 4.0 5.0 6.0 7.0; 7.0 8.0 9.0 10.0; 10.0 11.0 12.0 13.0],
]
for A in matrices
  println("m", size(A, 1), " -> ")
  println("  determinant = ", detm(A))
  println("  permanent   = ", perm(A), "\n")
end
