# Original example from this collection (not a Rosetta Code task): Fibonacci search
# Transliterated from main_py.py.
# Indices are 0-based like the Python version; Julia arrays start at 1, so element i is lys[i + 1].
function fibonacci_search(lys::Vector{Int64}, val::Int64)
    n = length(lys)
    fib_m_minus_2 = 0
    fib_m_minus_1 = 1
    fib_m = fib_m_minus_1 + fib_m_minus_2
    while fib_m < n
        fib_m_minus_2 = fib_m_minus_1
        fib_m_minus_1 = fib_m
        fib_m = fib_m_minus_1 + fib_m_minus_2
    end
    index = -1
    while fib_m > 1
        i = min(index + fib_m_minus_2, n - 1)
        if lys[i + 1] < val
            fib_m = fib_m_minus_1
            fib_m_minus_1 = fib_m_minus_2
            fib_m_minus_2 = fib_m - fib_m_minus_1
            index = i
        elseif lys[i + 1] > val
            fib_m = fib_m_minus_2
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2
            fib_m_minus_2 = fib_m - fib_m_minus_1
        else
            return i
        end
    end
    # the element at 0-based index + 1 is lys[index + 2]
    if fib_m_minus_1 != 0 && index < n - 1 && lys[index + 2] == val
        return index + 1
    end
    return -1
end

function report(lys, val)
    index = fibonacci_search(lys, val)
    println(index >= 0 ? "$val: index $index" : "$val: not in the list")
end

numbers = Int64[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
println(numbers)
for val in Int64[6, 1, 11, 0, 12]
    report(numbers, val)
end

primes = Int64[2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
println(primes)
for val in Int64[2, 3, 13, 29, 31, 1, 12, 40]
    report(primes, val)
end
