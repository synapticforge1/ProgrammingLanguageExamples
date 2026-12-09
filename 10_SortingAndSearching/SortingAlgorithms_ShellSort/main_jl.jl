# Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function shellsort!(a::Array{Int})::Array{Int}
    incr = div(length(a), 2)
    while incr > 0
        for i in incr+1:length(a)
            j = i
            tmp = a[i]
            while j > incr && a[j - incr] > tmp
                a[j] = a[j-incr]
                j -= incr
            end
            a[j] = tmp
        end
        if incr == 2
            incr = 1
        else
            incr = floor(Int, incr * 5.0 / 11)
        end
    end
    return a
end

x = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
println(join(x, " "))
shellsort!(x)
println(join(x, " "))
@assert issorted(x)
