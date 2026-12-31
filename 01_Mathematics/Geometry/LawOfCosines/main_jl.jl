# Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# RC's filtertriangles and numnotsame are kept; the triples are now sorted as a list and printed as main_py.py prints them.
sqdict(n) = Dict([(x*x, x) for x in 1:n])
numnotsame(arrarr) = sum(map(x -> !all(y -> y == x[1], x), arrarr))

function filtertriangles(N)
    sqd = sqdict(N)
    t60 = Vector{Vector{Int}}()
    t90 = Vector{Vector{Int}}()
    t120 = Vector{Vector{Int}}()
    for x in 1:N, y in 1:x
        xsq, ysq, xy = (x*x, y*y, x*y)
        if haskey(sqd, xsq + ysq - xy)
            push!(t60, sort([x, y, sqd[xsq + ysq - xy]]))
        elseif haskey(sqd, xsq + ysq)
            push!(t90, sort([x, y, sqd[xsq + ysq]]))
        elseif haskey(sqd, xsq + ysq + xy)
            push!(t120, sort([x, y, sqd[xsq + ysq + xy]]))
        end
    end
    sort(t60), sort(t90), sort(t120)
end

tri60, tri90, tri120 = filtertriangles(13)
println("Integer triangular triples for sides 1..13:")
for (angle, tri) in ((90, tri90), (60, tri60), (120, tri120))
    println("  ", lpad(angle, 3), " degrees has ", length(tri), " solutions:")
    println("    [", join(["($(t[1]), $(t[2]), $(t[3]))" for t in tri], ", "), "]")
end
println("Extra credit: $(numnotsame(filtertriangles(10000)[1]))")
