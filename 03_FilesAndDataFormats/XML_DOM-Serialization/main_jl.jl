# Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the standard library only (LightXML is a package; its create_root/new_child/add_text calls become a small hand-written DOM). See ATTRIBUTION.md.

# A minimal DOM: an element has a name, text and child elements.
mutable struct Node
    name::String
    text::String
    children::Vector{Node}
end
Node(name, text = "") = Node(name, text, Node[])

# Pretty-print like Python's minidom: text-only elements stay on one line.
function serialize(n::Node, depth::Int, lines::Vector{String})
    pad = repeat(" ", 4 * depth)
    if isempty(n.children)
        push!(lines, "$pad<$(n.name)>$(n.text)</$(n.name)>")
        return
    end
    push!(lines, "$pad<$(n.name)>")
    for c in n.children
        serialize(c, depth + 1, lines)
    end
    push!(lines, "$pad</$(n.name)>")
end

# create the root node and its first child with the inner content
xroot = Node("root")
push!(xroot.children, Node("element", "Some text here"))

lines = String[]
serialize(xroot, 0, lines)
println("<?xml version=\"1.0\" ?>")
for l in lines
    println(l)
end
