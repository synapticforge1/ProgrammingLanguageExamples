# Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
# Adapted from the Rosetta Code Julia solution (GFDL 1.3): its InsertionSort and QuickSort calls are kept; bubble, radix and shell sorts, which the RC Julia code lacks, are added from the Rosetta Code Java solution; the RC timing driver is replaced. See ATTRIBUTION.md.
insertion!(a) = sort!(a, alg=InsertionSort)
quick!(a) = sort!(a, alg=QuickSort)

function bubble!(a)
    n = length(a)
    while n != 0
        n2 = 0
        for i in 2:n
            if a[i-1] > a[i]
                a[i], a[i-1] = a[i-1], a[i]
                n2 = i - 1
            end
        end
        n = n2
    end
end

function radix!(a)
    isempty(a) && return
    mx = maximum(a)
    exponent = 1
    while mx ÷ exponent > 0
        output = zeros(Int, length(a))
        count = zeros(Int, 10)
        for v in a
            count[(v ÷ exponent) % 10 + 1] += 1
        end
        for i in 2:10
            count[i] += count[i-1]
        end
        for i in length(a):-1:1
            t = (a[i] ÷ exponent) % 10 + 1
            output[count[t]] = a[i]
            count[t] -= 1
        end
        a .= output
        exponent *= 10
    end
end

function shell!(a)
    for gap in (701, 301, 132, 57, 23, 10, 4, 1)  # Marcin Ciura's gap sequence
        for i in gap+1:length(a)
            temp = a[i]
            j = i
            while j > gap && a[j-gap] > temp
                a[j] = a[j-gap]
                j -= gap
            end
            a[j] = temp
        end
    end
end

ones_seq(n) = fill(1, n)
ascending_seq(n) = collect(1:n)

# Fixed-seed LCG so every language produces the same sequence
function random_seq(n)
    state = UInt32(12345)
    a = Vector{Int}(undef, n)
    for i in 1:n
        state = (state * UInt32(1103515245) + UInt32(12345)) & UInt32(0x7fffffff)
        a[i] = 1 + Int(state >> 8) % (10 * n)
    end
    return a
end

function main()
    sorts = [("Bubble", bubble!), ("Insert", insertion!), ("Quick", quick!), ("Radix", radix!), ("Shell", shell!)]
    sequences = [("All Ones", ones_seq), ("Ascending", ascending_seq), ("Random", random_seq)]
    for n in (1, 10, 100, 300)
        for (seq_title, make) in sequences
            for (sort_title, sort!) in sorts
                a = make(n)
                t = @elapsed sort!(a)
                println(seq_title, " ", sort_title, " n=", n, " sorted=", issorted(a), " sum=", sum(a))
                println(stderr, "time ", seq_title, " ", sort_title, " n=", n, ": ", round(Int, t * 1e6), " us")
            end
        end
    end
end

main()
