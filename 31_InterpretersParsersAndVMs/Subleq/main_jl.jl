# Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
# Changed from the RC code besides the data: a plain array with +1 indexes replaces OffsetArrays (standard library only).
module Subleq

function interpret(allwords::AbstractVector{Int})
    words = copy(allwords)
    buf = IOBuffer()
    ip = 0
    while true
        a, b, c = words[ip+1:ip+3]
        ip += 3
        if a < 0
            print("Enter a character: ")
            words[b+1] = parse(Int, readline(stdin))
        elseif b < 0
            print(buf, Char(words[a+1]))
        else
            words[b+1] -= words[a+1]
            if words[b+1] ≤ 0
                ip = c
            end
            ip < 0 && break
        end
    end
    return String(take!(buf))
end

# rsc/subleqCode.txt: the number of words, then the words
interpret(src::AbstractString) = interpret(parse.(Int, split(src))[2:end])

end  # module Subleq

using .Subleq

print(Subleq.interpret(read("rsc/subleqCode.txt", String)))
