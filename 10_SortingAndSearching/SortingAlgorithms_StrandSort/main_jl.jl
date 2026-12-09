# Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.13 (append! of a single spliced element replaced by push!) and the shared test data. See ATTRIBUTION.md.
function mergelist(a, b)
    out = Vector{Int}()
    while !isempty(a) && !isempty(b)
        if a[1] < b[1]
            push!(out, popfirst!(a))
        else
            push!(out, popfirst!(b))
        end
    end
    append!(out, a)
    append!(out, b)
    out
end

function strand(a)
    i, s = 1, [popfirst!(a)]
    while i < length(a) + 1
        if a[i] > s[end]
            push!(s, splice!(a, i))
        else
            i += 1
        end
    end
    s
end

strandsort(a) = (out = strand(a); while !isempty(a) out = mergelist(out, strand(a)) end; out)

v = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
println(join(v, " "))
println(join(strandsort(v), " "))
