# Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function sleepsort(V::Vector{T}) where {T <: Real}
    U = Vector{T}()
    sizehint!(U, length(V))
    @sync for v in V
        @async begin
            sleep(abs(v) * 0.05)
            (v < 0 ? pushfirst! : push!)(U, v)
        end
    end
    return U
end

v = [3, 1, 4, 1, 5, 9, 2, 6]
println(join(v, " "))
println(join(sleepsort(v), " "))
