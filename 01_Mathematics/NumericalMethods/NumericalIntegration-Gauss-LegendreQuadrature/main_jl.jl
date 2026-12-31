# Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using LinearAlgebra
using Printf

# nodes and weights from the eigenvalues and eigenvectors of the Jacobi matrix (Golub-Welsch)
function gauss(a, b, N)
    λ, Q = eigen(SymTridiagonal(zeros(N), [n / sqrt(4n^2 - 1) for n = 1:N-1]))
    @. (λ + 1) * (b - a) / 2 + a, [2Q[1, i]^2 for i = 1:N] * (b - a) / 2
end

for n in 3:9
    x, w = gauss(-3, 3, n)
    @printf("%d   %.10g\n", n, sum(exp.(x) .* w))
end
