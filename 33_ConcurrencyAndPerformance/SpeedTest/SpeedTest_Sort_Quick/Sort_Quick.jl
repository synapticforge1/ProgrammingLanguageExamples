function quick_sort(A,i,j)
    if j > i
        pivot = A[rand(i:j)] # random element of A
        left, right = i, j
        while left <= right
            while A[left] < pivot
                left += 1
            end
            while A[right] > pivot
                right -= 1
            end
            if left <= right
                A[left], A[right] = A[right], A[left]
                left += 1
                right -= 1
            end
        end
        quick_sort(A,i,right)
        quick_sort(A,left,j)
    end
    return A
end

function main()
    println("Unsorted Array:")
    array = [29,99,27,41,66,28,44,78,87,19,31,76,58,88,83,97,12,21,44]
    println(array)
    println("")
    quick_sort(array, 1, length(array))
    println("Sorted Array in Ascending Order:")
    println(array)
    println("")
end

@time main()