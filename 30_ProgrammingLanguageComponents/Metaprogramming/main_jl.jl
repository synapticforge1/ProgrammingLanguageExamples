# Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated because Primes is not in the standard library. See ATTRIBUTION.md.
# Changed (D72): the `using Primes` line became a small isprime function; the macros are the RC code.
macro dowhile(condition, block)
    quote
        while true
            $(esc(block))
            if !$(esc(condition))
                break
            end
        end
    end
end 

macro dountil(condition, block)
    quote
        while true
            $(esc(block))
            if $(esc(condition))
                break
            end
        end
    end
end 

isprime(n) = n > 1 && all(n % d != 0 for d in 2:isqrt(n))

arr = [7, 31]

@dowhile (!isprime(arr[1]) && !isprime(arr[2])) begin
    println(arr)
    arr .+= 1
end
println("Done.")

@dountil (isprime(arr[1]) || isprime(arr[2])) begin
    println(arr)
    arr .+= 1
end
println("Done.")

