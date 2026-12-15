# Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function tokenize2(s::AbstractString, sep::Char, esc::Char)
    SPE = "\ufffe"
    SPF = "\uffff"
    s = replace(s, "$esc$esc" => SPE) |>
        s -> replace(s, "$esc$sep" => SPF) |>
        s -> last(s) == esc ? string(replace(s[1:end-1], esc => ""), esc) : replace(s, esc => "")
    return map(split(s, sep)) do token
        token = replace(token, SPE => esc)
        return replace(token, SPF => sep)
    end
end

tokens = tokenize2("one^|uno||three^^^^|four^^^|^cuatro|", '|', '^')
println("[", join(["'" * t * "'" for t in tokens], ", "), "]")
