# Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: {} brackets, ", " separators). See ATTRIBUTION.md.
# The RC solution's stretch task (a 3D plot with Plots.jl) is not done: Plots is a third-party package and no other language in this folder draws a plot.
struct Point{T, N}
    v::Vector{T}
end

function centroid(points::Vector{Point{T, N}}) where N where T
    arr = zeros(T, N)
    for p in points, (i, x) in enumerate(p.v)
        arr[i] += x
    end
    return Point{T, N}(arr / length(points))
end

function centroid(arr)
    isempty(arr) && return Point{Float64, 0}(arr)
    n = length(arr[begin])
    t = typeof(arr[begin][begin])
    return centroid([Point{t, n}(v) for v in arr])
end

const testvecs = [[[1], [2], [3]],
                  [(8, 2), (0, 0)],
                  [[5, 5, 0], [10, 10, 0]],
                  [[1.0, 3.1, 6.5], [-2, -5, 3.4], [-7, -4, 9.0], [2.0, 0.0, 3.0],],
                  [[0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0],],
                 ]

# Julia prints a Float64 in the shortest round-trip form with ".0" on a whole number, like Python's repr
braces(v) = "{" * join(string.(Float64.(collect(v))), ", ") * "}"

function test_centroids(tests)
    for t in tests
        isempty(t) && error("The empty set of points $t has no centroid")
        vvec = [Point{Float64, length(t[begin])}(collect(v)) for v in t]
        println("{", join(braces.(t), ", "), "} => Centroid: ", braces(centroid(vvec).v))
    end
end

test_centroids(testvecs)
