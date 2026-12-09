# JRMHybridSort - hybrid sort benchmark (original work; not a Rosetta Code task)
# Transliterated from main_py.py.
# The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
# (dense non-negative range) or Julia's built-in sort! (default algorithm) otherwise.
using Printf

builtin_sort!(a) = sort!(a)

function radix_sort!(a::Vector{Int32}, mx::Int32)
    n = length(a)
    tmp = similar(a)
    src, dst = a, tmp
    shift = 0
    while shift < 32 && (mx >> shift) > 0
        cnt = zeros(Int, 257)
        @inbounds for i in 1:n
            cnt[Int((src[i] >> shift) & 255) + 2] += 1
        end
        for i in 1:256
            cnt[i + 1] += cnt[i]
        end
        @inbounds for i in 1:n
            k = Int((src[i] >> shift) & 255) + 1
            cnt[k] += 1
            dst[cnt[k]] = src[i]
        end
        src, dst = dst, src
        shift += 8
    end
    if src !== a
        copyto!(a, src)
    end
    return a
end

function engine_sort!(a::Vector{Int32})
    n = length(a)
    is_sorted = true
    is_rev = true
    mn = a[1]
    mx = a[1]
    @inbounds for i in 2:n
        a[i] < a[i-1] && (is_sorted = false)
        a[i] > a[i-1] && (is_rev = false)
        a[i] < mn && (mn = a[i])
        a[i] > mx && (mx = a[i])
    end
    is_sorted && return a
    if is_rev
        reverse!(a)
        return a
    end
    if Int64(mx) - Int64(mn) < Int64(n) * 5 && mn >= 0
        radix_sort!(a, mx)
    else
        builtin_sort!(a)
    end
    return a
end

function hybrid_sort!(a::Vector{Int32})
    n = length(a)
    if n < 10000
        return builtin_sort!(a)
    end
    f, m, l = a[1], a[n ÷ 2 + 1], a[n]
    structured = (f <= m <= l) || (f >= m >= l)
    return structured ? builtin_sort!(a) : engine_sort!(a)
end

const SEED = Ref(UInt64(0))
function lcg()
    SEED[] = (SEED[] * 1664525 + 1013904223) & 0xFFFFFFFF
    return SEED[]
end

function make_data(scene::Int, size::Int)
    d = Vector{Int32}(undef, size)
    SEED[] = 12345
    for i in 0:size-1
        d[i+1] = scene == 0 ? 1 :
                 scene == 1 ? i :
                 scene == 2 ? Int32((lcg() >> 8) % (size + 1)) :
                 size - i
    end
    return d
end

function main()
    sizes = [1000, 10000, 100000, 1000000]
    scenes = ["ones", "ascending", "random", "descending"]
    names = ["sort!_builtin", "RADIX_ENGINE", "JULIA_HYBRID"]
    algos = [builtin_sort!, engine_sort!, hybrid_sort!]
    # warm-up so JIT compilation is not timed
    for f in algos
        f(make_data(2, 20000))
    end
    ok = true
    println(rpad("Algorithm", 20) * join([" " * rpad(string(s), 10) for s in sizes]))
    for sc in 0:3
        println("\n--- Data: $(scenes[sc+1]) ---")
        for al in 1:3
            row = rpad(names[al], 20)
            for n in sizes
                d = make_data(sc, n)
                s1 = sum(Int64, d)
                t0 = time_ns()
                algos[al](d)
                t1 = time_ns()
                s2 = sum(Int64, d)
                (issorted(d) && s1 == s2) || (ok = false)
                row *= rpad(@sprintf("%.4f", (t1 - t0) / 1e9), 11)
            end
            println(row)
        end
    end
    if !ok
        println("verified: FAILED")
        exit(1)
    end
    println("verified: all results sorted")
end

main()
