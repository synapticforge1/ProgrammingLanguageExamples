# Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for current Julia (occursin) and the shared output. See ATTRIBUTION.md.
# Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
c = '\u25b3'

loc = ""
for name in ("LC_ALL", "LC_CTYPE", "LANG")
    v = get(ENV, name, "")
    if !isempty(v)
        global loc = v
        break
    end
end

if occursin(r"UTF"i, loc)
    println(c)
else
    println(stderr, "Unicode support is not announced by the locale.")
    println(c)
end
