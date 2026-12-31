# Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
# Transliterated from main_py.py (the Rosetta Code Julia solution draws with Makie and keeps coordinates, not indexes, in its faces, so it cannot print the shared points and faces listing). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The mesh is a list of points and a list of quad faces (indexes into the points, counted from 0 as in the listing), as in the Python and Go solutions.
using Printf

# %.14g (14 significant digits, ties to even, D74), plus ".0" on a whole number (Python's repr); zero prints as 0.0
function fmt(x)
    x == 0 && return "0.0"
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

# one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
function subdivide(pts, faces)
    np = length(pts)
    nf = length(faces)

    # face point: average of the face's points
    fp = [zeros(3) for _ in 1:nf]
    for f in 1:nf, j in 1:3
        s = 0.0
        for k in 1:4
            s += pts[faces[f][k] + 1][j]
        end
        fp[f][j] = s / 4
    end

    # edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    keys = Int[]
    for f in 1:nf, k in 1:4
        a = faces[f][k]
        b = faces[f][mod1(k + 1, 4)]
        push!(keys, (min(a, b) * 1000 + max(a, b)) * 1000 + (f - 1))
    end
    sort!(keys)
    elo = Int[]; ehi = Int[]
    ec = Vector{Float64}[]; ep = Vector{Float64}[]
    i = 1
    while i <= length(keys)
        lo = keys[i] ÷ 1000000
        hi = keys[i] ÷ 1000 % 1000
        f1 = keys[i] % 1000
        f2 = f1
        if i + 1 <= length(keys) && keys[i + 1] ÷ 1000 == keys[i] ÷ 1000
            f2 = keys[i + 1] % 1000
            i += 2
        else
            i += 1
        end
        c = zeros(3); p = zeros(3)
        for j in 1:3
            s = pts[lo + 1][j] + pts[hi + 1][j]
            c[j] = s / 2
            t = fp[f1 + 1][j] + fp[f2 + 1][j]
            cfp = t / 2
            u = c[j] + cfp
            p[j] = u / 2
        end
        push!(elo, lo); push!(ehi, hi)
        push!(ec, c); push!(ep, p)
    end
    ne = length(elo)

    # sums of the face points and of the edge centers around each point
    tf = [zeros(3) for _ in 1:np]
    te = [zeros(3) for _ in 1:np]
    cf = zeros(Int, np)
    ce = zeros(Int, np)
    for f in 1:nf, k in 1:4
        v = faces[f][k] + 1
        for j in 1:3
            tf[v][j] = tf[v][j] + fp[f][j]
        end
        cf[v] += 1
    end
    for e in 1:ne, v0 in (elo[e], ehi[e])
        v = v0 + 1
        for j in 1:3
            te[v][j] = te[v][j] + ec[e][j]
        end
        ce[v] += 1
    end

    # new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    newp = Vector{Float64}[]
    for v in 1:np
        n = Float64(cf[v])
        m1 = (n - 3.0) / n
        m2 = 1.0 / n
        m3 = 2.0 / n
        q = zeros(3)
        for j in 1:3
            afp = tf[v][j] / cf[v]
            ame = te[v][j] / ce[v]
            p1 = pts[v][j] * m1
            p2 = afp * m2
            p3 = ame * m3
            p4 = p1 + p2
            q[j] = p4 + p3
        end
        push!(newp, q)
    end
    append!(newp, fp)
    append!(newp, ep)

    # each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    newf = Vector{Int}[]
    for f in 1:nf
        q = zeros(Int, 4)
        ed = fill(-1, 4)
        for k in 1:4
            a = faces[f][k]
            b = faces[f][mod1(k + 1, 4)]
            lo = min(a, b)
            hi = max(a, b)
            q[k] = a
            for e in 1:ne
                if elo[e] == lo && ehi[e] == hi
                    ed[k] = np + nf + (e - 1)
                    break
                end
            end
        end
        for k in 1:4
            push!(newf, [q[k], ed[k], np + (f - 1), ed[mod1(k + 3, 4)]])
        end
    end
    return newp, newf
end

points = [
    [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
    [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0],
]
faces = [
    [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4],
]
println("Catmull-Clark subdivision of a cube, 2 iterations")
for it in 1:2
    global points, faces = subdivide(points, faces)
    println("iteration $it: $(length(points)) points, $(length(faces)) faces")
end
println("points")
for (i, p) in enumerate(points)
    println("$(i - 1) $(fmt(p[1])) $(fmt(p[2])) $(fmt(p[3]))")
end
println("faces")
for (i, f) in enumerate(faces)
    println("$(i - 1) $(f[1]) $(f[2]) $(f[3]) $(f[4])")
end
