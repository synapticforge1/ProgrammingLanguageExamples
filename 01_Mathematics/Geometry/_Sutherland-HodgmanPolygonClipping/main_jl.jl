# Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output: Luxor is not used (a small Point type replaces its Point and the PNG drawing); it prints the vertices (each value rounded to 14 significant digits with @sprintf %.14g, D74) and writes plot.svg (D16). See ATTRIBUTION.md.
using Printf

struct Point
    x::Float64
    y::Float64
end

isinside(p, a, b) = (b.x - a.x) * (p.y - a.y) > (b.y - a.y) * (p.x - a.x)

function intersection(a, b, s, f)
    dc = [a.x - b.x, a.y - b.y]
    dp = [s.x - f.x, s.y - f.y]
    n1 = a.x * b.y - a.y * b.x
    n2 = s.x * f.y - s.y * f.x
    n3 = 1.0 / (dc[1] * dp[2] - dc[2] * dp[1])
    Point((n1 * dp[1] - n2 * dc[1]) * n3, (n1 * dp[2] - n2 * dc[2]) * n3)
end

function clipSH(spoly, cpoly)
    outarr = spoly
    q = cpoly[end]
    for p in cpoly
        inarr = outarr
        outarr = Point[]
        s = inarr[end]
        for vtx in inarr
            if isinside(vtx, q, p)
                if !isinside(s, q, p)
                    push!(outarr, intersection(q, p, s, vtx))
                end
                push!(outarr, vtx)
            elseif isinside(s, q, p)
                push!(outarr, intersection(q, p, s, vtx))
            end
            s = vtx
        end
        q = p
    end
    outarr
end

# %.14g, plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

# hundredths as an integer, so every language writes the same text: 116.67
function svgpath(pts)
    parts = String[]
    for (i, p) in enumerate(pts)
        x = floor(Int, p.x * 100 + 0.5)
        y = floor(Int, p.y * 100 + 0.5)
        push!(parts, @sprintf("%s %d.%02d %d.%02d", i == 1 ? "M" : "L", x ÷ 100, x % 100, y ÷ 100, y % 100))
    end
    return join(parts, " ") * " Z"
end

subjectp = [Point(50, 150), Point(200, 50), Point(350, 150), Point(350, 300),
    Point(250, 300), Point(200, 250), Point(150, 350), Point(100, 250), Point(100, 200)]

clipp = [Point(100, 100), Point(300, 100), Point(300, 300), Point(100, 300)]

clipped = clipSH(subjectp, clipp)

println("Clipped polygon:")
for p in clipped
    println("(", fmt(p.x), ", ", fmt(p.y), ")")
end

svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n" *
    "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n" *
    "<path d=\"" * svgpath(subjectp) * "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n" *
    "<path d=\"" * svgpath(clipp) * "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n" *
    "<path d=\"" * svgpath(clipped) * "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n" *
    "</svg>\n"
open("plot.svg", "w") do f
    write(f, svg)
end
println("Wrote plot.svg")
