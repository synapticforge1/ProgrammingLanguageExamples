# Original example from this collection (not a Rosetta Code task): Interpolation search
# Transliterated from main_py.py.
# Julia arrays start at 1; low, high and index count from 0 like the Python, so an element is a[index + 1].

function interpolation_search(a::Vector{Int64}, val::Int64)
    low = 0
    high = length(a) - 1
    while low <= high && val >= a[low + 1] && val <= a[high + 1]
        if a[low + 1] == a[high + 1]
            return low  # val lies between two equal numbers, so it is that number
        end
        index = low + trunc(Int64, (high - low) / (a[high + 1] - a[low + 1]) * (val - a[low + 1]))
        if a[index + 1] == val
            return index
        end
        if a[index + 1] < val
            low = index + 1
        else
            high = index - 1
        end
    end
    return -1
end

function show_search(a, val)
    index = interpolation_search(a, val)
    println(index >= 0 ? "$val: index $index" : "$val: not in the list")
end

numbers = Int64[1, 2, 3, 4, 5, 6, 7, 8]
println(numbers)
for val in Int64[6, 1, 8, 0, 9]
    show_search(numbers, val)
end

primes = Int64[2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
println(primes)
for val in Int64[2, 3, 13, 29, 31, 1, 12, 40]
    show_search(primes, val)
end

single = Int64[4]
println(single)
show_search(single, Int64(4))
