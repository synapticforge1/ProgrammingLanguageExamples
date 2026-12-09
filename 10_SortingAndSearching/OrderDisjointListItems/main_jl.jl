# Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.13 (DomainError now needs arguments). See ATTRIBUTION.md.
function order_disjoint(m::T, n::T) where T <: AbstractArray
    rlen = length(n)
    rdis = zeros(Int, rlen)
    for (i, e) in enumerate(n)
        j = something(findfirst(==(e), m), 0)
        while j in rdis && j != 0
            j = something(findnext(==(e), m, j+1), 0)
        end
        rdis[i] = j
    end
    if 0 in rdis
        throw(DomainError(n, "an item of n is missing from m"))
    end
    sort!(rdis)
    p = copy(m)
    p[rdis] .= n
    return p
end

# whitespace-separated words if the text has a space, else single characters
toks(s) = occursin(' ', s) ? String.(split(s)) : [string(c) for c in s]

cases = [("the cat sat on the mat", "mat cat"), ("the cat sat on the mat", "cat mat"),
    ("ABCABCABC", "CACA"), ("ABCABDABE", "EADA"), ("AB", "B"), ("AB", "BA"), ("ABBA", "BA"),
    ("", ""), ("A", "A"), ("AB", ""), ("ABBA", "AB"), ("ABAB", "AB"), ("ABAB", "BABA"),
    ("ABCCBA", "ACAC"), ("ABCCBA", "CACA")]

for (ds, is) in cases
    m = toks(ds)
    n = toks(is)
    a = rpad("'" * join(m, " ") * "'", 24)
    b = rpad("'" * join(n, " ") * "'", 9)
    p = join(order_disjoint(m, n), " ")
    println("Data M: ", a, " Order N: ", b, " -> M' '", p, "'")
end
