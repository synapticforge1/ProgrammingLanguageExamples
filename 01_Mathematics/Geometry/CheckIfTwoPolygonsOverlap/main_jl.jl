# Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
# Transliterated from main_py.py (Rosetta Code has a Julia solution, but it needs the Polyhedra, GLPK and Plots packages and prints intersection points, not True/False). Task text: GFDL 1.3. See ATTRIBUTION.md.
dot2(v1, v2) = v1[1] * v2[1] + v1[2] * v2[2]

function get_axes(poly)
    axes = Vector{Tuple{Float64,Float64}}()
    n = length(poly)
    for i in 1:n
        v1 = poly[i]
        j = i == n ? 1 : i + 1
        v2 = poly[j]
        edge = (v1[1] - v2[1], v1[2] - v2[2])
        push!(axes, (-edge[2], edge[1]))
    end
    return axes
end

function project_onto_axis(poly, axis)
    min_proj = max_proj = dot2(axis, poly[1])
    for i in 2:length(poly)
        p = dot2(axis, poly[i])
        if p < min_proj
            min_proj = p
        elseif p > max_proj
            max_proj = p
        end
    end
    return (min_proj, max_proj)
end

projections_overlap(proj1, proj2) = !(proj1[2] < proj2[1] || proj2[2] < proj1[1])

function polygons_overlap(poly1, poly2)
    for axis in vcat(get_axes(poly1), get_axes(poly2))
        proj1 = project_onto_axis(poly1, axis)
        proj2 = project_onto_axis(poly2, axis)
        if !projections_overlap(proj1, proj2)
            return false
        end
    end
    return true
end

poly_str(poly) = "{" * join(["{$(Int(p[1])), $(Int(p[2]))}" for p in poly], ", ") * "}"

function report(n1, p1, n2, p2)
    r = polygons_overlap(p1, p2) ? "True" : "False"
    println("$n1 = $(poly_str(p1)), \n$n2 = $(poly_str(p2)) \n=> $n1 and $n2 overlap? $r\n")
end

poly1 = [(0.0, 0.0), (0.0, 2.0), (1.0, 4.0), (2.0, 2.0), (2.0, 0.0)]
poly2 = [(4.0, 0.0), (4.0, 2.0), (5.0, 4.0), (6.0, 2.0), (6.0, 0.0)]
poly3 = [(1.0, 0.0), (1.0, 2.0), (5.0, 4.0), (9.0, 2.0), (9.0, 0.0)]

report("poly1", poly1, "poly2", poly2)
report("poly1", poly1, "poly3", poly3)
report("poly2", poly2, "poly3", poly3)
