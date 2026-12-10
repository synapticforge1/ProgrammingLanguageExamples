// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Tree {
    value: i32;
    kids: Tree[];
    isLeaf: bool;
    constructor(value: i32, kids: Tree[], isLeaf: bool) {
        this.value = value;
        this.kids = kids;
        this.isLeaf = isLeaf;
    }
}

function leaf(v: i32): Tree { return new Tree(v, [], true); }
function branch(kids: Tree[]): Tree { return new Tree(0, kids, false); }

function flat(t: Tree): string {
    if (t.isLeaf) return t.value.toString();
    let parts: string[] = [];
    for (let i = 0; i < t.kids.length; i++) parts.push(flat(t.kids[i]));
    return "(" + parts.join(", ") + ")";
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
function pprint(t: Tree, indent: i32): string {
    if (t.isLeaf) return t.value.toString();
    let parts: string[] = [];
    for (let i = 0; i < t.kids.length; i++) parts.push(pprint(t.kids[i], indent + 1));
    return "(" + parts.join(",\n" + " ".repeat(indent + 1)) + ")";
}

const trees: Tree[] = [
    branch([leaf(1), leaf(2), leaf(3), leaf(4), leaf(5), leaf(6), leaf(7), leaf(8)]),
    branch([leaf(1), branch([branch([leaf(2), leaf(3)]), branch([leaf(4), branch([leaf(5), branch([branch([leaf(6), leaf(7)]), leaf(8)])])])])]),
    branch([branch([branch([branch([leaf(1), leaf(2)]), leaf(3)]), leaf(4)]), leaf(5), leaf(6), leaf(7), leaf(8)]),
];
for (let i = 0; i < trees.length; i++) {
    console.log("\nTree " + flat(trees[i]) + " can be pprint'd as:");
    console.log(pprint(trees[i], 0));
}
