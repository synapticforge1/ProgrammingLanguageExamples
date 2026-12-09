# Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
# Transliterated from main_py.py (the Rosetta Code Julia entry plots a graph). Task text: GFDL 1.3. See ATTRIBUTION.md.
flat(t::Tuple) = "(" * join(map(flat, t), ", ") * ")"
flat(t) = string(t)

# A tuple prints "(", its elements one per line at one column further in, and ")".
pprint(t::Tuple, indent = 0) = "(" * join([pprint(e, indent + 1) for e in t], ",\n" * " " ^ (indent + 1)) * ")"
pprint(t, indent = 0) = string(t)

for tree in [(1, 2, 3, 4, 5, 6, 7, 8),
             (1, ((2, 3), (4, (5, ((6, 7), 8))))),
             ((((1, 2), 3), 4), 5, 6, 7, 8)]
    println("\nTree ", flat(tree), " can be pprint'd as:")
    println(pprint(tree))
end
