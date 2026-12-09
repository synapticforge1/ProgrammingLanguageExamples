# Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function cocktailshakersort!(A::AbstractVector)
    beginindex, endindex = 1, length(A) - 1

    while beginindex <= endindex
        newbegin, newend = endindex, beginindex
        for idx in beginindex:endindex
            if A[idx] > A[idx + 1]
                A[idx + 1], A[idx] = A[idx], A[idx + 1]
                newend = idx
            end
        end
        # end has another in correct place, so narrow end by 1
        endindex = newend - 1

        for idx in endindex:-1:beginindex
            if A[idx] > A[idx + 1]
                A[idx + 1], A[idx] = A[idx], A[idx + 1]
                newbegin = idx
            end
        end
        # beginning has another in correct place, so narrow beginning by 1
        beginindex = newbegin + 1
    end
    A
end

sort_array!(a) = cocktailshakersort!(a)

a = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0]
println(join(a, " "))
sort_array!(a)
println(join(a, " "))
