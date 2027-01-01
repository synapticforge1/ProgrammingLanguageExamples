# Original example from this collection (not a Rosetta Code task): Jump search
# Transliterated from main_py.py.
# Julia arrays start at 1; left, right and i count from 0 like the Python, so an element is a[i + 1].

function jump_search(a::Vector{Int64}, val::Int64)
    len = length(a)
    jump = trunc(Int64, sqrt(len))
    left, right = 0, 0
    while left < len && a[left + 1] <= val
        right = min(len - 1, left + jump)
        if a[left + 1] <= val && a[right + 1] >= val
            break
        end
        left += jump
    end
    if left >= len || a[left + 1] > val
        return -1
    end
    right = min(len - 1, right)
    i = left
    while i <= right && a[i + 1] <= val
        if a[i + 1] == val
            return i
        end
        i += 1
    end
    return -1
end

function show_search(a, val)
    index = jump_search(a, val)
    println(index >= 0 ? "$val: index $index" : "$val: not in the list")
end

numbers = Int64[1, 2, 3, 4, 5, 6, 7, 8, 9]
println(numbers)
for val in Int64[5, 1, 9, 0, 10]
    show_search(numbers, val)
end

primes = Int64[2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
println(primes)
for val in Int64[2, 3, 13, 29, 31, 1, 12, 40]
    show_search(primes, val)
end
