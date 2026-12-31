# Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
# Transliterated from main_py.py (the Rosetta Code Julia solution needs the Polyhedra and CDDLib packages and prints a different format). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Andrew's monotone chain on integer points, sorted by x only as main_py.py does.
struct Point
    x::Int
    y::Int
end

# true if the three points make a counter-clockwise turn
ccw(a::Point, b::Point, c::Point) = (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x)

function convex_hull(pts::Vector{Point})
    isempty(pts) && return Point[]
    p = sort(pts, by = q -> q.x)   # sort is stable for this algorithm (mergesort)
    h = Point[]

    # lower hull
    for pt in p
        while length(h) >= 2 && !ccw(h[end-1], h[end], pt)
            pop!(h)
        end
        push!(h, pt)
    end

    # upper hull
    t = length(h) + 1
    for i in length(p)-1:-1:1
        pt = p[i]
        while length(h) >= t && !ccw(h[end-1], h[end], pt)
            pop!(h)
        end
        push!(h, pt)
    end

    pop!(h)
    return h
end

points = [
    Point(16, 3), Point(12, 17), Point(0, 6), Point(-4, -6), Point(16, 6),
    Point(16, -7), Point(16, -3), Point(17, -4), Point(5, 19), Point(19, -8),
    Point(3, 16), Point(12, 13), Point(3, -4), Point(17, 5), Point(-3, 15),
    Point(-3, -9), Point(0, 11), Point(-9, -3), Point(-4, -2), Point(12, 10),
]

hull = convex_hull(points)
println("Convex Hull: [", join(["($(p.x), $(p.y))" for p in hull], ", "), "]")
