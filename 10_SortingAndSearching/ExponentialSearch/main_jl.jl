# Original example from this collection (not a Rosetta Code task): Exponential search
# Transliterated from main_py.py.
# Indices are 0-based like the Python version; Julia arrays start at 1, so element i is lys[i + 1].
function binary_search(lys::AbstractVector{Int64}, val::Int64)
    first = 0
    last = length(lys) - 1
    index = -1
    while first <= last && index == -1
        mid = (first + last) ÷ 2
        if lys[mid + 1] == val
            index = mid
        elseif val < lys[mid + 1]
            last = mid - 1
        else
            first = mid + 1
        end
    end
    return index
end

function exponential_search(lys::AbstractVector{Int64}, val::Int64)
    lys[1] == val && return 0
    index = 1
    while index < length(lys) && lys[index + 1] <= val
        index *= 2
    end
    return binary_search(@view(lys[1:min(index, length(lys))]), val)
end

function report(lys, val)
    index = exponential_search(lys, val)
    println(index >= 0 ? "$val: index $index" : "$val: not in the list")
end

numbers = Int64[1, 2, 3, 4, 5, 6, 7, 8]
println(numbers)
for val in Int64[3, 1, 8, 0, 9]
    report(numbers, val)
end

primes = Int64[2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
println(primes)
for val in Int64[2, 3, 13, 29, 31, 1, 12, 40]
    report(primes, val)
end
