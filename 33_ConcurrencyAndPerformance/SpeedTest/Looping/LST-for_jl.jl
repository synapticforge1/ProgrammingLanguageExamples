using Dates

function main()
    st = now()
    for i in 1:100000
        print("$i ")
    end
    println()
    println("$(Millisecond(now() - st)) ms")
end

main()

