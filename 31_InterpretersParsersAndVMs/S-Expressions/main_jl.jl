# Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.x (Meta.parse, occursin, replace with pairs). See ATTRIBUTION.md.
# Changed (D99): the parsed list is read as data (the RC code ran it with eval, which runs any code in the text).
function rewritequotedparen(s)
    segments = split(s, "\"")
    for i in 1:length(segments)
        if i & 1 == 0  # even i
            ret = replace(segments[i], r"\(" => s"_O_PAREN")
            segments[i] = replace(ret, r"\)" => s"_C_PAREN")
        end
    end
    join(segments, "\"")
end

# The parsed list as Python prints it: strings and symbols in single quotes, numbers bare.
function repr_py(x)
    x isa Vector && return "[" * join(map(repr_py, x), ", ") * "]"
    x isa Symbol && return "'" * String(x) * "'"
    x isa String && return "'" * x * "'"
    return string(x)
end

# The list written back on one line; strings holding white space or parentheses are quoted.
function write_sexp(x)
    x isa Vector && return "(" * join(map(write_sexp, x), " ") * ")"
    x isa String && occursin(r"[\s()]", x) && return "\"" * x * "\""
    return string(x)
end

removewhitespace(s) = replace(replace(s, r"\n" => " "), r"^\s*(\S.*\S)\s*$" => s"\1")
quote3op(s) = replace(s, r"([\$\!\@\#\%]{3})" => s"\"\1\"")
paren2bracket(s) = replace(replace(s, r"\(" => s"["), r"\)" => s"]")
# The shared input has blanks just inside the brackets; the original input had none.
tightenbrackets(s) = replace(replace(s, r"\[\s+" => "["), r"\s+\]" => "]")
data2symbol(s) = replace(s, "[data" => "[:data")
unrewriteparens(s) = replace(replace(s, "_C_PAREN" => ")"), "_O_PAREN" => "(")
addcommas(s) = replace(replace(s, r"\]\s*\[" => "],["), r" (?![a-z])" => ",")

inputstring = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))"

println("Input S-expression: '", replace(inputstring, "\n" => "\\n"), "'")
processed = (inputstring |> removewhitespace |> rewritequotedparen |> quote3op
                        |> paren2bracket |> tightenbrackets |> data2symbol |> unrewriteparens |> addcommas)
# Meta.parse runs nothing; only lists, symbols, numbers and strings are accepted.
function todata(ex)
    ex isa Expr && ex.head == :vect && return Any[todata(a) for a in ex.args]
    ex isa QuoteNode && ex.value isa Symbol && return ex.value
    ex isa Union{Number, String} && return ex
    error("not an S-expression: $ex")
end
nat = todata(Meta.parse(processed))
println("\nParsed to Python: ", repr_py(nat))
println("\nThen back to: '", write_sexp(nat), "'")
