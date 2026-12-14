# Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
# Transliterated from main_py.py (the Rosetta Code Julia solution only calls the NearestNeighbors package, which cannot count visited nodes the same way). Task text: GFDL 1.3. See ATTRIBUTION.md.
using Printf

struct KdNode
    dom_elt::Vector{Float64}
    split::Int
    left::Union{KdNode,Nothing}
    right::Union{KdNode,Nothing}
end

struct Orthotope
    min::Vector{Float64}
    max::Vector{Float64}
end

struct KdTree
    n::Union{KdNode,Nothing}
    bounds::Orthotope
end

sqd(p1, p2) = sum((c1 - c2)^2 for (c1, c2) in zip(p1, p2))

# Construct the tree: sort on the split coordinate, take the median, cycle the coordinates.
function nk2(split::Int, exset::Vector{Vector{Float64}})
    isempty(exset) && return nothing
    exset = sort(exset, by = p -> p[split + 1])
    m = length(exset) ÷ 2 + 1            # 1-based index of the median
    d = exset[m]
    while m + 1 <= length(exset) && exset[m + 1][split + 1] == d[split + 1]
        m += 1
    end
    d = exset[m]
    s2 = (split + 1) % length(d)
    return KdNode(d, split, nk2(s2, exset[1:m-1]), nk2(s2, exset[m+1:end]))
end

KdTree(pts::Vector{Vector{Float64}}, bounds::Orthotope) = KdTree(nk2(0, pts), bounds)

# Moore's table 6.4, with a count of the nodes visited. Returns (nearest, dist_sqd, nodes_visited).
function nn(k::Int, kd::Union{KdNode,Nothing}, target, hr::Orthotope, max_dist_sqd::Float64)
    kd === nothing && return (zeros(k), Inf, 0)

    nodes_visited = 1
    s = kd.split + 1
    pivot = kd.dom_elt
    left_hr = Orthotope(copy(hr.min), copy(hr.max))
    right_hr = Orthotope(copy(hr.min), copy(hr.max))
    left_hr.max[s] = pivot[s]
    right_hr.min[s] = pivot[s]

    if target[s] <= pivot[s]
        nearer_kd, nearer_hr = kd.left, left_hr
        further_kd, further_hr = kd.right, right_hr
    else
        nearer_kd, nearer_hr = kd.right, right_hr
        further_kd, further_hr = kd.left, left_hr
    end

    nearest, dist_sqd, nv = nn(k, nearer_kd, target, nearer_hr, max_dist_sqd)
    nodes_visited += nv

    if dist_sqd < max_dist_sqd
        max_dist_sqd = dist_sqd
    end
    d = (pivot[s] - target[s])^2
    if d > max_dist_sqd
        return (nearest, dist_sqd, nodes_visited)
    end
    d = sqd(pivot, target)
    if d < dist_sqd
        nearest = pivot
        dist_sqd = d
        max_dist_sqd = dist_sqd
    end

    n2_nearest, n2_dist, nv2 = nn(k, further_kd, target, further_hr, max_dist_sqd)
    nodes_visited += nv2
    if n2_dist < dist_sqd
        nearest = n2_nearest
        dist_sqd = n2_dist
    end
    return (nearest, dist_sqd, nodes_visited)
end

find_nearest(k, t::KdTree, p) = nn(k, t.n, p, t.bounds, Inf)

fmt(p) = "[" * join((@sprintf("%.6f", c) for c in p), ", ") * "]"

function show_nearest(k, heading, kd, p)
    println(heading, ":")
    println("Point:            ", fmt(p))
    nearest, dist_sqd, nodes_visited = find_nearest(k, kd, p)
    println("Nearest neighbor: ", fmt(nearest))
    println("Distance:         ", @sprintf("%.6f", sqrt(dist_sqd)))
    println("Nodes visited:    ", nodes_visited)
    println()
end

# minstd generator (start 1), so every language gets the same points
const STATE = Ref(1)

function random_value()
    STATE[] = STATE[] * 48271 % 2147483647
    return STATE[] / 2147483647.0
end

random_point(k) = [random_value() for _ in 1:k]

random_points(k, n) = [random_point(k) for _ in 1:n]

function main()
    kd1 = KdTree([[2.0, 3.0], [5.0, 4.0], [9.0, 6.0], [4.0, 7.0], [8.0, 1.0], [7.0, 2.0]],
                 Orthotope([0.0, 0.0], [10.0, 10.0]))
    show_nearest(2, "Wikipedia example data", kd1, [9.0, 2.0])

    N = 1000
    kd2 = KdTree(random_points(3, N), Orthotope([0.0, 0.0, 0.0], [1.0, 1.0, 1.0]))
    show_nearest(2, "k-d tree with $N random 3D points", kd2, random_point(3))
end

main()
