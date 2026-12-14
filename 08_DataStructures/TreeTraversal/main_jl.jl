# Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
tree = Any[1, Any[2, Any[4, Any[7, Any[],
                                          Any[]],
                                   Any[]],
                            Any[5, Any[],
                                   Any[]]],
                     Any[3, Any[6, Any[8, Any[],
                                          Any[]],
                                   Any[9, Any[],
                                          Any[]]],
                            Any[]]]

preorder(t, f) = if !isempty(t)
                     f(t[1]); preorder(t[2], f); preorder(t[3], f)
                 end

inorder(t, f) = if !isempty(t)
                    inorder(t[2], f); f(t[1]); inorder(t[3], f)
                end

postorder(t, f) = if !isempty(t)
                      postorder(t[2], f); postorder(t[3], f); f(t[1])
                  end

# right, left, node
reverse_preorder(t, f) = if !isempty(t)
                             reverse_preorder(t[3], f); reverse_preorder(t[2], f); f(t[1])
                         end

levelorder(t, f) = while !isempty(t)
                       t = mapreduce(x -> isa(x, Number) ? (f(x); []) : x, vcat, t)
                   end

# level order, collected and read backwards
function bottom_up_order(t, f)
    seen = Int[]
    levelorder(t, x -> push!(seen, x))
    foreach(f, reverse(seen))
end

show_traversal(label, traversal) = begin
    seen = Int[]
    traversal(tree, x -> push!(seen, x))
    println(label, " ", join(seen, " "))
end

show_traversal("  preorder:", preorder)
show_traversal("   inorder:", inorder)
show_traversal(" postorder:", postorder)
show_traversal("levelorder:", levelorder)
println()
println("The generalisation of function dfs allows:")
show_traversal("    reverse_preorder:", reverse_preorder)
println("The generalisation of function ls allows:")
show_traversal("     bottom_up_order:", bottom_up_order)
