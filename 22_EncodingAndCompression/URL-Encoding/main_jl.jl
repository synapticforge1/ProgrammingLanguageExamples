# Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
# Transliterated from main_c.c (the Rosetta Code Julia solution needs the HTTP package, which is not in the standard library). Task text: GFDL 1.3. See ATTRIBUTION.md.
function encode(s::AbstractString)
    out = IOBuffer()
    for c in codeunits(s)
        if (UInt8('0') <= c <= UInt8('9')) || (UInt8('A') <= c <= UInt8('Z')) || (UInt8('a') <= c <= UInt8('z'))
            write(out, c)
        else
            write(out, '%', uppercase(string(c, base = 16, pad = 2)))
        end
    end
    return String(take!(out))
end

for s in ["http://foo bar/", "Hello, World! ~-._*'()+ é€"]
    println(encode(s))
end
