# Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# iterative version (RC code block 1); 1-based, returns 0 when not found
function binarysearch(lst::Vector{T}, val::T) where T
    low = 1
    high = length(lst)
    while low ≤ high
        mid = (low + high) ÷ 2
        if lst[mid] > val
            high = mid - 1
        elseif lst[mid] < val
            low = mid + 1
        else
            return mid
        end
    end
    return 0
end

# recursive version (RC code block 2)
function binarysearch_rec(lst::Vector{T}, value::T, low=1, high=length(lst)) where T
    if isempty(lst) return 0 end
    if low ≥ high
        if low > high || lst[low] != value
            return 0
        else
            return low
        end
    end
    mid = (low + high) ÷ 2
    if lst[mid] > value
        return binarysearch_rec(lst, value, low, mid-1)
    elseif lst[mid] < value
        return binarysearch_rec(lst, value, mid+1, high)
    else
        return mid
    end
end

# convert Julia's 1-based result (0 = not found) to the shared 0-based report
function report(x, i)
    if i > 0
        println("$x is at index $(i - 1).")
    else
        println("$x is not found.")
    end
end

a = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782]
report(2, binarysearch(a, 2))
report(782, binarysearch(a, 782))
report(5, binarysearch_rec(a, 5))
report(-31, binarysearch_rec(a, -31))
