# Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
# Transliterated from main_c.c (the Rosetta Code Julia solution needs the URIParser package; Julia has no URL decoder in its standard library). Task text: GFDL 1.3. See ATTRIBUTION.md.
function decode(s::AbstractString)
    bytes = codeunits(s)
    out = UInt8[]
    i = 1
    while i <= length(bytes)
        b = bytes[i]
        if b == UInt8('+')
            push!(out, UInt8(' '))
            i += 1
        elseif b == UInt8('%') && i + 2 <= length(bytes)
            push!(out, parse(UInt8, String(bytes[i+1:i+2]); base = 16))
            i += 3
        else
            push!(out, b)
            i += 1
        end
    end
    return String(out)
end

for enc in ["http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"]
    println(decode(enc))
end
