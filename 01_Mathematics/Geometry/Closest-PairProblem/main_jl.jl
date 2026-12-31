# Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
# Transliterated from main_py.py (the Rosetta Code Julia solution is a brute-force search over five fixed points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
# state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
using Printf

mutable struct XY
    x::Float64
    y::Float64
    key::Int64
end

distance(p1::XY, p2::XY) = sqrt((p2.x - p1.x) * (p2.x - p1.x) + (p2.y - p1.y) * (p2.y - p1.y))

function closest_pair(input::Vector{XY})
    length(input) < 2 && error("2 points required")
    s = copy(input)
    scale = 100.0
    dxi = 0.0
    j = 1
    while true
        rp = mod(j, length(s)) + 1
        xi = s[rp]
        dxi = 2 * scale
        for p in 1:length(s)
            if p != rp
                dq = distance(xi, s[p])
                if dq < dxi
                    dxi = dq
                end
            end
        end
        inv_b = 3 / dxi
        mx = trunc(Int64, scale * inv_b) + 1
        hm = Dict{Int64,Int}()
        for p in s
            key = trunc(Int64, p.x * inv_b) * mx + trunc(Int64, p.y * inv_b)
            p.key = key
            hm[key] = get(hm, key, 0) + 1
        end
        s2 = XY[]
        nx = (-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1)
        for p in s
            nn = 0
            for ofs in nx
                nn += get(hm, p.key + ofs, 0)
                if nn > 1
                    push!(s2, p)
                    break
                end
            end
        end
        isempty(s2) && break
        s = s2
        j += 1
    end
    inv_b2 = 1 / dxi
    mx2 = trunc(Int64, scale * inv_b2) + 1
    hm2 = Dict{Int64,Vector{Int}}()
    for i in 1:length(s)
        p = s[i]
        key = trunc(Int64, p.x * inv_b2) * mx2 + trunc(Int64, p.y * inv_b2)
        p.key = key
        push!(get!(hm2, key, Int[]), i)
    end
    distance_min = scale * 2
    pair = nothing
    nx2 = (-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1)
    for ip in 1:length(s)
        p = s[ip]
        for ofs in nx2
            cell = get(hm2, p.key + ofs, nothing)
            cell === nothing && continue
            for iq in cell
                if ip != iq
                    d1 = distance(p, s[iq])
                    if d1 < distance_min
                        distance_min = d1
                        pair = (p, s[iq])
                    end
                end
            end
        end
    end
    return pair
end

state = 1
function coord()
    global state
    state = state * 48271 % 2147483647
    return (state % 100000000) / 1e6
end

function main()
    n = 20000
    points = XY[]
    for _ in 1:n
        x = coord()
        y = coord()
        push!(points, XY(x, y, 0))
    end
    r = closest_pair(points)
    if r !== nothing
        p1, p2 = r
        @printf("Point 1: {X: %.6f, Y: %.6f}\n", p1.x, p1.y)
        @printf("Point 2: {X: %.6f, Y: %.6f}\n", p2.x, p2.y)
        @printf("Distance: %.10f\n", distance(p1, p2))
    end
end

main()
