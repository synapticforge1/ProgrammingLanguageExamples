# Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
# Transliterated from main_py.py (Rosetta Code's Julia entry only splits with a regex and shows no separators). Task text: GFDL 1.3. See ATTRIBUTION.md.
function multisplit(text::String, sep::Vector{String})
    matches = String[]
    lastmatch = 1            # 1-based start of the pending text
    i = 1
    while i <= ncodeunits(text)
        matched = false
        for (j, s) in enumerate(sep)
            if startswith(SubString(text, i), s)
                if i > lastmatch
                    push!(matches, "'" * text[lastmatch:i-1] * "'")
                end
                push!(matches, "($(j - 1), $(i - 1))")
                i += ncodeunits(s)
                lastmatch = i
                matched = true
                break
            end
        end
        matched || (i += 1)
    end
    if i > lastmatch
        push!(matches, "'" * text[lastmatch:i-1] * "'")
    end
    return "[" * join(matches, ", ") * "]"
end

println(multisplit("a!===b=!=c", ["==", "!=", "="]))
println(multisplit("a!===b=!=c", ["!=", "==", "="]))
