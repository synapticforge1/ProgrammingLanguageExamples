// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (the Rosetta Code JavaScript solutions draw DOM or Unicode trees). Task text: GFDL 1.3. See ATTRIBUTION.md.
const flat = t => Array.isArray(t) ? "(" + t.map(flat).join(", ") + ")" : String(t);

// A tuple prints "(", its elements one per line at one column further in, and ")".
function pprint(t, indent = 0) {
    if (!Array.isArray(t)) return String(t);
    return "(" + t.map(e => pprint(e, indent + 1)).join(",\n" + " ".repeat(indent + 1)) + ")";
}

const trees = [
    [1, 2, 3, 4, 5, 6, 7, 8],
    [1, [[2, 3], [4, [5, [[6, 7], 8]]]]],
    [[[[1, 2], 3], 4], 5, 6, 7, 8],
];
for (const tree of trees) {
    console.log("\nTree " + flat(tree) + " can be pprint'd as:");
    console.log(pprint(tree));
}
