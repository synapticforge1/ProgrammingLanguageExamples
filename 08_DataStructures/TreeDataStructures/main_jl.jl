# Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
# Transliterated from main_py.py (the Rosetta Code Julia solution works on indented text, not the shared nest and indent structures). Task text: GFDL 1.3. See ATTRIBUTION.md.

# nest form: a (name, children) tuple; indent form: a vector of (depth, name)

to_indent(node, depth = 0, flat = Tuple{Int,String}[]) = begin
    push!(flat, (depth, node[1]))
    for child in node[2]
        to_indent(child, depth + 1, flat)
    end
    flat
end

# Consumes the items at this depth from pos[] on, adding them (and their descendants) to children.
function to_nest!(flat, pos, depth, children)
    while pos[] <= length(flat) && flat[pos[]][1] == depth
        kids = Any[]
        push!(children, (flat[pos[]][2], kids))
        pos[] += 1
        to_nest!(flat, pos, depth + 1, kids)
    end
end

# Python repr of a nest node: ('name', [child, ...])
repr_node(n) = "('" * n[1] * "', " * repr_list(n[2]) * ")"
repr_list(kids) = "[" * join(repr_node.(kids), ", ") * "]"

# pprint with width 25: break what does not fit
function pp(n, indent, allow)
    r = repr_node(n)
    length(r) <= 25 - indent - allow && return r
    return "('" * n[1] * "',\n" * " "^(indent + 1) * pp_list(n[2], indent + 1, allow + 1) * ")"
end

function pp_list(kids, indent, allow)
    r = repr_list(kids)
    length(r) <= 25 - indent - allow && return r
    n = length(kids)
    parts = [pp(k, indent + 1, i == n ? allow + 1 : 1) for (i, k) in enumerate(kids)]
    return "[" * join(parts, ",\n" * " "^(indent + 1)) * "]"
end

function pp_indent(flat)
    items = ["($(d), '$(name)')" for (d, name) in flat]
    one = "[" * join(items, ", ") * "]"
    return length(one) <= 25 ? one : "[" * join(items, ",\n ") * "]"
end

nest = ("RosettaCode", Any[("rocks", Any[("code", Any[]), ("comparison", Any[]), ("wiki", Any[])]),
                           ("mocks", Any[("trolling", Any[])])])
println("Start Nest format:")
println(pp(nest, 0, 0))

println("\n... To Indent format:")
as_ind = to_indent(nest)
println(pp_indent(as_ind))

println("\n... To Nest format:")
kids = Any[]
to_nest!(as_ind, Ref(2), 1, kids)
as_nest = (as_ind[1][2], kids)
println(pp(as_nest, 0, 0))

nest == as_nest || println("Whoops round-trip issues")
