# Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to write an SVG file instead of using Plots (D16). See ATTRIBUTION.md.
x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
# y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
y10 = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800]

function plot(path, x, y10)
    px = [40 + 36 * xi for xi in x]
    py = [260 - div(yi * 12 + 50, 100) for yi in y10]
    lines = String[
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">",
        "<rect width=\"400\" height=\"300\" fill=\"white\"/>",
        "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>",
        "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>",
    ]
    for xi in x
        push!(lines, "<text x=\"$(40 + 36 * xi)\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">$xi</text>")
    end
    for v in 0:50:200
        push!(lines, "<text x=\"34\" y=\"$(260 - div(v * 12, 10) + 4)\" font-size=\"11\" text-anchor=\"end\">$v</text>")
    end
    points = join(["$a,$b" for (a, b) in zip(px, py)], " ")
    push!(lines, "<polyline fill=\"none\" stroke=\"blue\" points=\"$points\"/>")
    for (a, b) in zip(px, py)
        push!(lines, "<circle cx=\"$a\" cy=\"$b\" r=\"3\" fill=\"red\"/>")
    end
    push!(lines, "</svg>")
    write(path, join(lines, "\n") * "\n")
end

plot("plot.svg", x, y10)
println("Wrote plot.svg with $(length(x)) points")
