# Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to read rsc/input.txt instead of an embedded AST. See ATTRIBUTION.md.
# Changed (D99): the tree is calculated directly and variables live in a Dict. The RC code put the text of the tree into Julia source and ran it with eval, so a string in the input file could run any code. Also: Negate works.
struct Anode
    node_type::String
    left::Union{Nothing, Anode}
    right::Union{Nothing, Anode}
    value::Union{Nothing, String}
end

make_leaf(t, v) = Anode(t, nothing, nothing, v)
make_node(t, l, r) = Anode(t, l, r, nothing)

const OP2 = Dict("Multiply" => *, "Divide" => div, "Mod" => rem, "Add" => +, "Subtract" => -,
                 "Less" => <, "Greater" => >, "LessEqual" => <=, "GreaterEqual" => >=,
                 "Equal" => ==, "NotEqual" => !=, "And" => (x, y) -> tobool(x) && tobool(y), "Or" => (x, y) -> tobool(x) || tobool(y))
const OP1 = Dict("Not" => x -> !tobool(x), "Negate" => -)

tobool(i::Int) = (i != 0)

const variables = Dict{String, Int}()

function load_ast(io)
    line = strip(readline(io))
    line_list = filter(x -> x != nothing, match(r"(?:(\w+)\s+(\d+|\w+|\".*\")|(\w+|;))", line).captures)
    text = line_list[1]
    if text == ";"
        return nothing
    end
    node_type = text
    if length(line_list) > 1
        return make_leaf(line_list[1], line_list[2])
    end
    left = load_ast(io)
    right = load_ast(io)
    return make_node(line_list[1], left, right)
end

function interp(x)
    if x == nothing return nothing
    elseif x.node_type == "Integer" return parse(Int, x.value)
    elseif x.node_type == "Identifier" return get(variables, x.value, 0)
    elseif x.node_type == "String" return replace(replace(x.value, "\"" => ""), "\\n" => "\n")
    elseif x.node_type == "Assign" variables[x.left.value] = interp(x.right); return nothing
    elseif x.node_type in keys(OP2) return Int(OP2[x.node_type](interp(x.left), interp(x.right)))
    elseif x.node_type in keys(OP1) return Int(OP1[x.node_type](interp(x.left)))
    elseif x.node_type ==  "If" tobool(interp(x.left)) ? interp(x.right.left) : interp(x.right.right); return nothing
    elseif x.node_type == "While" while tobool(interp(x.left)) interp(x.right) end; return nothing
    elseif x.node_type == "Prtc" print(Char(interp(x.left))); return nothing
    elseif x.node_type in ["Prti", "Prts"] print(interp(x.left)); return nothing
    elseif x.node_type == "Sequence" interp(x.left); interp(x.right); return nothing
    else
        throw("unknown node type: $x")
    end
end

const lio = open(isempty(ARGS) ? "rsc/input.txt" : ARGS[1])

interp(load_ast(lio))
