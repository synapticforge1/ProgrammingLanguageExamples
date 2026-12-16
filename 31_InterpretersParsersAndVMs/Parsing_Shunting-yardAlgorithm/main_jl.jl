# Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.13 (isnumeric for isnumber) and the shared output. See ATTRIBUTION.md.

# the steps: token, action, RPN output, operator stack, notes
table = [["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]]

function parseinfix2rpn(s)
    outputq = []
    opstack = []
    row(v, action, note) = push!(table, [v, action, join(outputq, ' '), join(opstack, ' '), note])
    infix = split(s)
    for tok in infix
        if all(isnumeric, tok)
            push!(outputq, tok)
            row(tok, "Add number to output", "")
        elseif tok == "("
            push!(opstack, tok)
            row(tok, "Push op token to stack", "")
        elseif tok == ")"
            v, note = tok, "Pop ops from stack to output"
            while !isempty(opstack) && (op = pop!(opstack)) != "("
               push!(outputq, op)
               row(v, "(Pop op)", note)
               v = note = ""
            end
            row(v, "(Pop & discard \"(\")", note)
            row(v, "Discard \")\"", "")
        else # operator
            v, note = tok, "Pop ops from stack to output"
            while !isempty(opstack)
                op = pop!(opstack)
                if Base.operator_precedence(Symbol(op)) > Base.operator_precedence(Symbol(tok)) ||
                   (Base.operator_precedence(Symbol(op)) ==
                     Base.operator_precedence(Symbol(tok)) && op != "^")
                    push!(outputq, op)
                    row(v, "(Pop op)", note)
                    v = note = ""
                else
                    push!(opstack, op)  # undo peek
                    break
                end
            end
            push!(opstack, tok)
            row(v, "Push op token to stack", "")
        end
    end
    note = "Drain stack to output"
    while !isempty(opstack)
        if (op = pop!(opstack)) == "("
            throw("mismatched parentheses")
        else
            push!(outputq, op)
            row("", "(Pop op)", note)
            note = ""
        end
    end
    outputq
end

teststring = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"
println("For infix expression: '$teststring'\n")
rpn = join(parseinfix2rpn(teststring), ' ')
widths = [maximum(length(r[i]) for r in table) for i in 1:5]
println(join([(pad = widths[i] - length(c); " "^(pad ÷ 2) * c * " "^(pad - pad ÷ 2)) for (i, c) in enumerate(table[1])], " "))
for r in table[2:end]
    println(join([rpad(c, widths[i]) for (i, c) in enumerate(r)], " "))
end
println("\n The final output RPN is: '$rpn'")
