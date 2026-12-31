# Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed from the RC code: iseq also tries the reversed face, toface sorts the edges first (so the perimeter matches
# main_py.py; RC's walk gave [11, 23, 17, 1] for F) and returns nothing instead of exiting on an invalid face; the output follows main_py.py.
iseq(f, g) = any(n -> f == circshift(g, n), 1:length(g)) || any(n -> f == circshift(reverse(g), n), 1:length(g))

function toface(evec)
    try
        edges = sort(collect(evec))
        ret = collect(edges[1])
        edges = edges[2:end]
        while !isempty(edges)
            i = findfirst(x -> ret[end] == x[1] || ret[end] == x[2], edges)
            push!(ret, ret[end] == edges[i][1] ? edges[i][2] : edges[i][1])
            deleteat!(edges, i)
        end
        return ret[1:end-1]
    catch
        return nothing
    end
end

const faces1 = [
    [[8, 1, 3], [1, 3, 8]],
    [[18, 8, 14, 10, 12, 17, 19], [8, 14, 10, 12, 17, 19, 18]]
]

const faces2 = [
    [(1, 11), (7, 11), (1, 7)], [(11, 23), (1, 17), (17, 23), (1, 11)],
    [(8, 14), (17, 19), (10, 12), (10, 14), (12, 17), (8, 18), (18, 19)],
    [(1, 3), (9, 11), (3, 11), (1, 11)]
]

println("Perimeter format equality checks:")
for (name, faces) in zip(["Q R", "U V"], faces1)
    a, b = split(name)
    println("  ", a, iseq(faces[1], faces[2]) ? " == " : " != ", b)
end

println("\nEdge to perimeter format translations:")
for (name, face) in zip("EFGH", faces2)
    shown = join(("($(a), $(b))" for (a, b) in sort(face)), ", ")
    println("  ", name, ": {", shown, "}")
    ret = toface(face)
    println("     -> ", ret === nothing ? ">>>Error! Invalid edge format<<<" : string(ret))
end
