# Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output (plain 1-based arrays instead of OffsetArrays, standard library only; adds the parenthesization listing of main_py.py). See ATTRIBUTION.md.
module MatrixChainMultiplications

function optim(a)
    n = length(a) - 1
    u = zeros(Int, n, n)
    v = fill(typemax(Int), n, n)
    u[:, 1] .= -1
    v[:, 1] .= 0
    for j in 2:n, i in 1:n-j+1, k in 1:j-1
        c = v[i, k] + v[i+k, j-k] + a[i] * a[i+k] * a[i+j]
        if c < v[i, j]
            u[i, j] = k
            v[i, j] = c
        end
    end
    return v[1, n], aux(u, 1, n)
end

function aux(u, i, j)
    k = u[i, j]
    if k < 0
        return string(Char('A' + i - 1))
    else
        return string('(', aux(u, i, k), aux(u, i + k, j - k), ")")
    end
end

# All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
function parens(n, k)
    r = String[]
    if n == 1
        push!(r, string(k))
    elseif n == 2
        push!(r, "[$k, $(k + 1)]")
    else
        for i in 1:n-1
            for u in parens(i, k)
                for v in parens(n - i, k + i)
                    push!(r, "[$u, $v]")
                end
            end
        end
    end
    return r
end

end  # module MatrixChainMultiplications

for u in MatrixChainMultiplications.parens(4, 0)
    println(u)
end
println()
for a in ([5, 6, 3, 1], [1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
          [1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10])
    cost, order = MatrixChainMultiplications.optim(a)
    println("Dims  : ", a)
    println("Order : ", order)
    println("Cost  : ", cost)
    println()
end
