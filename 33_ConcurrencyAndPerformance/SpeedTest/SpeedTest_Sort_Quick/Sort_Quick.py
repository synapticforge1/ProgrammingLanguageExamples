import random

def quick_sort(A,i,j):
    if j > i:
        pivot = A[random.randrange(j)] # random element of A
        left, right = i, j
        while left <= right:
            while A[left] < pivot:
                left += 1

            while A[right] > pivot:
                right -= 1
            
            if left <= right:
                A[left], A[right] = A[right], A[left]
                left += 1
                right -= 1

        quick_sort(A,i,right)
        quick_sort(A,left,j)

    return A

print("Unsorted Array:")
array = [29,99,27,41,66,28,44,78,87,19,31,76,58,88,83,97,12,21,44]
print(array)
print("")
quick_sort(array, 1-1, len(array)-1)
print("Sorted Array in Ascending Order:")
print(array)