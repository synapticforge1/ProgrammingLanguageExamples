# Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
# Fixed: the cache index halves the whole product; the original halved N - n first, so table entries shared an index (with 32 rows 3 * acos(0.5) came out as 3.6855).
using Printf

const N = 32
const step = 0.05
const xval_table = zeros(Float64, N)
const tsin_table = zeros(Float64, N)
const tcos_table = zeros(Float64, N)
const ttan_table = zeros(Float64, N)
const rsin_cache = Dict{Int, Float64}()
const rcos_cache = Dict{Int, Float64}()
const rtan_cache = Dict{Int, Float64}()

function rho(x, y, rhocache, i, n)
    if n < 0
        return 0.0
    elseif n == 0
        return y[i+1]
    end
    idx = div((N - 1 - n) * (N - n), 2) + i
    if !haskey(rhocache, idx)
        rhocache[idx] = (x[i+1] - x[i + n+1]) / (rho(x, y, rhocache, i, n - 1) -
            rho(x, y, rhocache, i + 1, n - 1)) + rho(x, y, rhocache, i + 1, n - 2)
    end
    rhocache[idx]
end

function thiele(x, y, r, xin, n)
    if n > N - 1
        return 1.0
    end
    rho(x, y, r, 0, n) - rho(x, y, r, 0, n - 2) + (xin - x[n + 1]) / thiele(x, y, r, xin, n + 1)
end

function thiele_tables()
    for i in 1:N
        xval_table[i] = (i-1) * step
        tsin_table[i] = sin(xval_table[i])
        tcos_table[i] = cos(xval_table[i])
        ttan_table[i] = tsin_table[i] / tcos_table[i]
    end
    @printf("%.10f\n", 6 * thiele(tsin_table, xval_table, rsin_cache, 0.5, 0))
    @printf("%.10f\n", 3 * thiele(tcos_table, xval_table, rcos_cache, 0.5, 0))
    @printf("%.10f\n", 4 * thiele(ttan_table, xval_table, rtan_cache, 1.0, 0))
end

thiele_tables()
