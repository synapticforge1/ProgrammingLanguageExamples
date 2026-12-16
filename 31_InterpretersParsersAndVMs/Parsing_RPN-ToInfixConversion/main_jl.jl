# Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (per-token trace in main_py's format, D56; a small printer gives minimal parentheses). See ATTRIBUTION.md.
function parseRPNstring(rpns)
    infix = []
    reps = String[]
    println("TOKEN  STACK")
    rpn = split(rpns)
    for tok in rpn
        if all(isnumeric, tok)
            push!(infix, parse(Int, tok))
            push!(reps, "'" * tok * "'")
        else
            last = pop!(infix)
            prev = pop!(infix)
            push!(infix, Expr(:call, Symbol(tok), prev, last))
            rl = pop!(reps)
            rp = pop!(reps)
            push!(reps, "Node(" * rl * ",'" * tok * "'," * rp * ")")
        end
        println(rpad(tok, 7) * "[" * join(reps, ", ") * "]")
    end
    infix
end

const PREC = Dict(:^ => 4, :* => 3, :/ => 3, :+ => 2, :- => 2)

# Minimal parentheses: a child is wrapped when it binds looser than its parent, or equally on the
# side where the parent is not associative (^ is right associative, the others left).
function unany(e)
    e isa Expr || return string(e)
    op, l, r = e.args
    p = PREC[op]
    ls, rs = unany(l), unany(r)
    if l isa Expr && (PREC[l.args[1]] < p || (PREC[l.args[1]] == p && op == :^))
        ls = "(" * ls * ")"
    end
    if r isa Expr && (PREC[r.args[1]] < p || (PREC[r.args[1]] == p && op != :^))
        rs = "(" * rs * ")"
    end
    return ls * " " * string(op) * " " * rs
end

for (i, rpn) in enumerate(["3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"])
    i > 1 && println()
    result = parseRPNstring(rpn)[1] |> unany
    println("Input:  ", rpn)
    println("Output: ", result)
end
