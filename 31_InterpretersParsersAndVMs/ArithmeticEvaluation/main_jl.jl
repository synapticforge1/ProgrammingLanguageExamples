# Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
# Transliterated from main_py.py (Rosetta Code's Julia entry is a REPL session that hands the string to Julia's own parser and eval; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
abstract type Node end

struct Leaf <: Node
    v::Float64
end

struct Bin <: Node
    opr::Char
    l::Node
    r::Node
end

function evaluate(n::Leaf)
    return n.v
end

function evaluate(n::Bin)
    a = evaluate(n.l)
    b = evaluate(n.r)
    n.opr == '+' && return a + b
    n.opr == '-' && return a - b
    n.opr == '*' && return a * b
    return a / b
end

# precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
stack_prec(op::Char) = op == '(' ? 0 : (op == '+' || op == '-') ? 2 : 3
# precedence an arriving operator reduces against (index 2 of main_py's tuple)
arrive_prec(op::Char) = op == '(' ? 8 : (op == '+' || op == '-') ? 2 : 3

mutable struct Yaccer
    operstak::Vector{Char}
    nodestak::Vector{Node}
    expect_value::Bool   # state1 (a value or open paren) versus state2 (an operator or close paren)
end

Yaccer() = Yaccer(Char[], Node[], true)

syntax_err(c) = println("parse error - near operator \"", c, "\"")

function redeuce!(y::Yaccer, precidence::Int)
    while !isempty(y.operstak)
        stack_prec(y.operstak[end]) < precidence && break
        oper = pop!(y.operstak)
        vrgt = pop!(y.nodestak)
        vlft = pop!(y.nodestak)
        push!(y.nodestak, Bin(oper, vlft, vrgt))
    end
end

function v!(y::Yaccer, valStrg::AbstractString)
    if !y.expect_value
        syntax_err(valStrg)
        return
    end
    push!(y.nodestak, Leaf(parse(Float64, valStrg)))
    y.expect_value = false
end

function o!(y::Yaccer, operchar::Char)
    if y.expect_value
        syntax_err(operchar)
        return
    end
    redeuce!(y, arrive_prec(operchar))
    push!(y.operstak, operchar)
    y.expect_value = true
end

function po!(y::Yaccer, operchar::Char)
    if !y.expect_value
        syntax_err(operchar)
        return
    end
    redeuce!(y, arrive_prec(operchar))
    push!(y.operstak, operchar)
    y.expect_value = true
end

function pc!(y::Yaccer, operchar::Char)
    if y.expect_value
        syntax_err(operchar)
        return
    end
    redeuce!(y, 1)
    if !isempty(y.operstak)
        pop!(y.operstak)        # pop off open parenthesis
    else
        println("Error - no open parenthesis matches close parens.")
    end
    y.expect_value = false
end

function end!(y::Yaccer)
    redeuce!(y, 0)
    return pop!(y.nodestak)
end

function lex(exprssn::String, p::Yaccer)
    bgn = 0                      # 0 means no number is being read; positions are 1-based
    cp = 0
    for c in exprssn
        cp += 1
        if c in "+-/*()"
            if bgn != 0
                v!(p, exprssn[bgn:cp-1])
                bgn = 0
            end
            if c == '('
                po!(p, c)
            elseif c == ')'
                pc!(p, c)
            else
                o!(p, c)
            end
        elseif c in " \t"
            if bgn != 0
                v!(p, exprssn[bgn:cp-1])
                bgn = 0
            end
        elseif c in "0123456789"
            if bgn == 0
                bgn = cp
            end
        else
            println("Invalid character in expression")
            if bgn != 0
                v!(p, exprssn[bgn:cp-1])
                bgn = 0
            end
        end
    end
    if bgn != 0
        v!(p, exprssn[bgn:cp])
        bgn = 0
    end
    return end!(p)
end

fmt(x::Float64) = x == floor(x) ? string(Int64(x)) : string(x)

expr = "(1+3)*7"
astTree = lex(expr, Yaccer())
println(expr, " = ", fmt(evaluate(astTree)))
