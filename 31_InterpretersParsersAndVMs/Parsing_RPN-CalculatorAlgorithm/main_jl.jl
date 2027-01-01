# Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed (D99): a token is an operator from a table or a number (eval ran any code in it).
# Numbers become Float64 so the stack prints as main_py does (a list of floats in Python's repr).
const OPS = Dict("+" => +, "-" => -, "*" => *, "/" => /, "^" => ^)

function rpn(s)
    stack = Float64[]
    for tok in split(s)
        if haskey(OPS, tok)
            arg2 = pop!(stack)
            arg1 = pop!(stack)
            push!(stack, OPS[tok](arg1, arg2))
        else
            push!(stack, parse(Float64, tok))
        end
        println("$tok [", join(stack, ", "), "]")
    end
    length(stack) != 1 && error("invalid RPN expression $s")
    return stack[1]
end
rpn("3 4 2 * 1 5 - 2 3 ^ ^ / +")
