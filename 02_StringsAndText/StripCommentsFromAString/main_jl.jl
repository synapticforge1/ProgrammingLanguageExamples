# Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using Printf

function striplinecomment(a::String, cchars::String="#;")
    b = strip(a)
    0 < length(cchars) || return b
    for c in cchars
        r = Regex(@sprintf "\\%c.*" c)
        b = replace(b, r => "")
    end
    strip(b)
end

s = "apples ; pears # and bananas"
println(striplinecomment(s, ";#"))
println(striplinecomment(s, "!"))
