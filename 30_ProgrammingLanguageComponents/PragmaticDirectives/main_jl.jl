# Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to deterministic data. See ATTRIBUTION.md.
x = [Float64(i + j) for i in 1:100, j in 1:100]
y = [Float64((i * j) % 7) for i in 1:100, j in 1:100]

# @inbounds turns off bounds checking for the block (a wrong index would then be undefined behaviour).
@inbounds begin
    for i = 1:100
        for j = 1:100
            x[i, j] *= y[i, j]
            y[i, j] += x[i, j]
        end
    end
end
println("@inbounds: sum(x) = ", sum(x), ", sum(y) = ", sum(y))

# Other macros that change how code is compiled.
@inline add(a, b) = a + b
@noinline sub(a, b) = a - b
println("@inline add(2, 3) = ", add(2, 3), ", @noinline sub(5, 3) = ", sub(5, 3))
println("@fastmath 1.5 + 2.5 = ", @fastmath(1.5 + 2.5))
@static if Sys.WORD_SIZE == 64
    println("@static if: 64-bit word size")
end
