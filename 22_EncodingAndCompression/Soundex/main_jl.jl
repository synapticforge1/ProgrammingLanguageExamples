# Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function soundex(s)
    char2num = Dict('B'=>1,'F'=>1,'P'=>1,'V'=>1,'C'=>2,'G'=>2,'J'=>2,'K'=>2,
        'Q'=>2,'S'=>2,'X'=>2,'Z'=>2,'D'=>3,'T'=>3,'L'=>4,'M'=>5,'N'=>5,'R'=>6)
    s = replace(s, r"[^a-zA-Z]" => "")
    if s == ""
        return ""
    end
    ret = "$(uppercase(s[1]))"
    hadvowel = false
    lastletternum = haskey(char2num, ret[1]) ? char2num[ret[1]] : ""
    for c in s[2:end]
        c = uppercase(c)
        if haskey(char2num, c)
            letternum = char2num[c]
            if letternum != lastletternum || hadvowel
                ret = "$ret$letternum"
                lastletternum = letternum
                hadvowel = false
            end
        elseif c in ('A', 'E', 'I', 'O', 'U', 'Y')
            hadvowel = true
        end
    end
    while length(ret) < 4
        ret *= "0"
    end
    ret[1:4]
end

pairs = [
    ("Ashcraft", "A261"), ("Ashcroft", "A261"), ("Gauss", "G200"), ("Ghosh", "G200"),
    ("Hilbert", "H416"), ("Heilbronn", "H416"), ("Lee", "L000"), ("Lloyd", "L300"),
    ("Moses", "M220"), ("Pfister", "P236"), ("Robert", "R163"), ("Rupert", "R163"),
    ("Rubin", "R150"), ("Tymczak", "T522"), ("Soundex", "S532"), ("Example", "E251"),
]
for (name, code) in pairs
    println(rpad(name, 9), " -> ", code, " -> ", soundex(name) == code)
end
