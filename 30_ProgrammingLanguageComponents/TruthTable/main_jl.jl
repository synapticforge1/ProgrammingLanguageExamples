# Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
# Transliterated from main_py.py (Rosetta Code's Julia solution is a macro that takes Julia syntax and collects variables from a Set in no fixed order, so it cannot print the shared table). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D99): the parsed text is calculated step by step and may hold only names, whole numbers, & | ^ ~ ! and parentheses. eval is gone: it runs any code in its text.
# Julia parses the text with Meta.parse, which runs nothing; Julia's xor is the operator ⊻, so ^ is replaced by ⊻ (the examples use parentheses, since ⊻ and | share one precedence level in Julia).
const OPS = Dict(:& => &, :| => |, :⊻ => xor, :~ => ~, :! => x -> x == 0 ? 1 : 0)

# The value of a parsed expression, with the variables in env.
function value(ex, env)
    ex isa Integer && return ex
    ex isa Symbol && haskey(env, ex) && return env[ex]
    if ex isa Expr && ex.head == :call && haskey(OPS, ex.args[1])
        return OPS[ex.args[1]]((value(a, env) for a in ex.args[2:end])...)
    end
    error("not a boolean expression: $ex")
end

# The parsed text, or nothing if it is not a boolean expression of these variables.
function parsed(text, syms)
    try
        ex = Meta.parse(replace(text, "^" => "⊻"))
        value(ex, Dict(s => 0 for s in syms))
        return ex
    catch
        return nothing
    end
end

while true
    print("\nBoolean expression: ")
    bexp = eof(stdin) ? "" : strip(readline())
    isempty(bexp) && break
    names = String[]
    for m in eachmatch(r"[A-Za-z_]\w*", bexp)
        m.match in names || push!(names, m.match)
    end
    syms = Symbol.(names)
    ex = parsed(bexp, syms)
    if ex === nothing
        println("\nNot a boolean expression: ", bexp)
        continue
    end
    println("\n", join(names, " "), " : ", bexp)
    for mask in 0:(2^length(names) - 1)
        values = [(mask >> (length(names) - i)) & 1 for i in 1:length(names)]
        println(join(values, " "), " : ", value(ex, Dict(zip(syms, values))))
    end
end
println("\nThank you")
