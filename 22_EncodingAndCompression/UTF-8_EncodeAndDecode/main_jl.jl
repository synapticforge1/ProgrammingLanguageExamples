# Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Julia's standard library has no Unicode character names, so the five names are listed here.
names = Dict("A" => "LATIN CAPITAL LETTER A",
             "ö" => "LATIN SMALL LETTER O WITH DIAERESIS",
             "Ж" => "CYRILLIC CAPITAL LETTER ZHE",
             "€" => "EURO SIGN",
             "𝄞" => "MUSICAL SYMBOL G CLEF")

println("Char  Name                                 Unicode  UTF-8         Decoded")
for t in ("A", "ö", "Ж", "€", "𝄞")
    cp = Int(first(t))
    bytes = codeunits(t)
    hex = join([uppercase(string(b, base=16, pad=2)) for b in bytes], " ")
    decoded = first(String(bytes))
    n = cp <= 0xFFFF ? 4 : 5
    m = cp <= 0xFFFF ? 12 : 11
    println(t, " "^(n - 1), "  ", rpad(names[t], 35), "  U+", uppercase(string(cp, base=16, pad=5)),
            "  ", rpad(hex, m), "  ", decoded)
end
