# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py (the Rosetta Code Julia solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
mutable struct Narcissistics
    max_len::Int
    power::Vector{Int}
    dsum::Vector{Int}
    count::Vector{Int}
    len::Int
    results::Vector{Int}
end

Narcissistics(max_len) = Narcissistics(max_len, zeros(Int, 10), zeros(Int, max_len + 1), zeros(Int, 10), 0, Int[])

function check_perm!(nc::Narcissistics)
    out = zeros(Int, 10)
    s = string(nc.dsum[1])
    for d in s
        c = Int(d) - Int('0')
        out[c + 1] += 1
        if out[c + 1] > nc.count[c + 1]
            return
        end
    end
    if length(s) == nc.len
        push!(nc.results, nc.dsum[1])
    end
end

# pos and d are the Python values; dsum is 1-based here, so dsum[0] is dsum[1] and dsum[pos] is dsum[pos + 1]
function narc2!(nc::Narcissistics, pos::Int, d::Int)
    if pos == 0
        check_perm!(nc)
        return
    end
    while true
        nc.dsum[pos] = nc.dsum[pos + 1] + nc.power[d + 1]
        nc.count[d + 1] += 1
        narc2!(nc, pos - 1, d)
        nc.count[d + 1] -= 1
        if d == 0
            break
        end
        d -= 1
    end
end

function show_len!(nc::Narcissistics, n::Int)
    nc.len = n
    empty!(nc.results)
    for i in 0:9
        nc.power[i + 1] = i^n
    end
    nc.dsum[n + 1] = 0
    narc2!(nc, n, 9)
    sort!(nc.results)
    output = "length $n: "
    for r in nc.results
        output *= string(r) * " "
    end
    println(output)
end

narc = Narcissistics(8)
for i in 1:narc.max_len
    show_len!(narc, i)
end
