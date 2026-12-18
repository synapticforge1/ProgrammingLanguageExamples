# Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
# Written for this collection from main_py.py (the Rosetta Code Julia solution needs the JSON package, which is not in Julia's standard library, so a small parser and writer are hand-made). Task text: GFDL 1.3. See ATTRIBUTION.md.

# A JSON object is a vector of key => value pairs (keeps the order), an array is a Vector{Any}.
skip_ws(s, i) = (while i <= ncodeunits(s) && isspace(s[i]); i += 1; end; i)

function parse_string(s, i)          # s[i] == '"'
    io = IOBuffer()
    i += 1
    while s[i] != '"'
        if s[i] == '\\'
            i += 1
            c = s[i]
            write(io, c == 'n' ? '\n' : c == 't' ? '\t' : c == 'r' ? '\r' : c == 'b' ? '\b' : c == 'f' ? '\f' : c)
        else
            write(io, s[i])
        end
        i += 1
    end
    return String(take!(io)), i + 1
end

function parse_value(s, i)
    i = skip_ws(s, i)
    c = s[i]
    if c == '{'
        obj = Pair{String,Any}[]
        i = skip_ws(s, i + 1)
        if s[i] == '}'
            return obj, i + 1
        end
        while true
            i = skip_ws(s, i)
            key, i = parse_string(s, i)
            i = skip_ws(s, i)
            i += 1                   # ':'
            val, i = parse_value(s, i)
            push!(obj, key => val)
            i = skip_ws(s, i)
            s[i] == ',' ? (i += 1) : return obj, i + 1
        end
    elseif c == '['
        arr = Any[]
        i = skip_ws(s, i + 1)
        if s[i] == ']'
            return arr, i + 1
        end
        while true
            val, i = parse_value(s, i)
            push!(arr, val)
            i = skip_ws(s, i)
            s[i] == ',' ? (i += 1) : return arr, i + 1
        end
    elseif c == '"'
        return parse_string(s, i)
    elseif startswith(SubString(s, i), "true")
        return true, i + 4
    elseif startswith(SubString(s, i), "false")
        return false, i + 5
    elseif startswith(SubString(s, i), "null")
        return nothing, i + 4
    else
        j = i
        while j <= ncodeunits(s) && s[j] in "+-0123456789.eE"
            j += 1
        end
        t = s[i:j-1]
        return (occursin(r"[.eE]", t) ? parse(Float64, t) : parse(Int, t)), j
    end
end

parse_json(s) = parse_value(s, 1)[1]

function to_json(x)
    if x === nothing
        "null"
    elseif x isa Bool
        x ? "true" : "false"
    elseif x isa Number
        string(x)
    elseif x isa AbstractString
        "\"" * replace(x, "\\" => "\\\\", "\"" => "\\\"", "\n" => "\\n", "\t" => "\\t", "\r" => "\\r") * "\""
    elseif x isa AbstractVector{<:Pair}
        "{" * join([to_json(k) * ":" * to_json(v) for (k, v) in x], ",") * "}"
    else
        "[" * join([to_json(v) for v in x], ",") * "]"
    end
end

sample = ["blue" => Any[1, 2], "ocean" => "water"]
println(to_json(sample))

data = parse_json("""{ "foo": 1, "bar": [10, "apples"] }""")
for (k, v) in data
    if k == "foo"
        println("foo = ", v)
    elseif k == "bar"
        println("bar = ", to_json(v))
    end
end
