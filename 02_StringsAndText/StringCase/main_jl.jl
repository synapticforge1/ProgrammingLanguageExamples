# Rosetta Code: String case - https://rosettacode.org/wiki/String_case
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
swapcase(s) = map(c -> isuppercase(c) ? lowercase(c) : uppercase(c), s)

# like Python's str.title(): a letter after a non-letter starts a word
function title(s)
    out = IOBuffer()
    prev_alpha = false
    for c in s
        a = isletter(c)
        print(out, a ? (prev_alpha ? lowercase(c) : uppercase(c)) : c)
        prev_alpha = a
    end
    String(take!(out))
end

# like Python's string.capwords(): capitalize each space-separated word
capwords(s) = join(map(uppercasefirst ∘ lowercase, split(s, ' ')), ' ')

println(uppercase("alphaBETA"))
println(lowercase("alphaBETA"))
println(swapcase("alphaBETA"))
println(uppercasefirst(lowercase("fOo bAR")))
println(title("fOo bAR"))
println(capwords("fOo bAR"))
println(title("foo's bar"))
println(capwords("foo's bar"))
