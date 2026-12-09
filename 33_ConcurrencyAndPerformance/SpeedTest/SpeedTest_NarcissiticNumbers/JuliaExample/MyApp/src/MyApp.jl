module MyApp

function isnarcissist(x)
    b = 0
    xs = string(x)
    l = length(xs)
    for i = 1:l
        b = b + parse(Int64,xs[i])^l
    end
    if x == b
        return true
    else
        return false
    end
end

function julia_main()::Cint
    n = 28
    global cnt = 1
    global i = 0
    println("Finding the first ", n, " Narcissistic numbers:")
    while cnt <= n
        if isnarcissist(i) == true
            println(cnt,", ",i)
            cnt += 1
        end
        i += 1
    end
    return 0
end

end # module MyApp
