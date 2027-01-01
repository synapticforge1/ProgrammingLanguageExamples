# Original example from this collection (not a Rosetta Code task): Bucket sort
# Transliterated from main_py.py.
using Printf

function insertion_sort!(bucket)
    for i in 2:length(bucket)
        value = bucket[i]
        j = i - 1
        while j >= 1 && value < bucket[j]
            bucket[j + 1] = bucket[j]
            j -= 1
        end
        bucket[j + 1] = value
    end
end

function bucket_sort(input)
    # Find the maximum value; it and the length of the list decide which value goes into which bucket
    n = length(input)
    size = maximum(input) / n

    # Create n empty buckets
    buckets = [Float64[] for _ in 1:n]

    # Put the values into the buckets based on the size (Julia counts the buckets from 1)
    for x in input
        j = trunc(Int, x / size)
        push!(buckets[j != n ? j + 1 : n], x)
    end

    # Sort the values within each bucket
    foreach(insertion_sort!, buckets)

    # Join the sorted buckets into a single list
    return reduce(vcat, buckets)
end

text(numbers) = "[" * join([@sprintf("%.2f", x) for x in numbers], ", ") * "]"

function main()
    # The numbers must be 0 or more, with at least one above 0
    for input in ([1.20, 0.22, 0.43, 0.36, 0.39, 0.27], [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7])
        println("ORIGINAL LIST:")
        println(text(input))
        println("SORTED LIST:")
        println(text(bucket_sort(input)))
    end
end

main()
