// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (the Rosetta Code Rust solution needs the old rustc_serialize and term_painter crates and draws a binary search tree). Task text: GFDL 1.3. See ATTRIBUTION.md.
enum Tree {
    Leaf(i32),
    Tuple(Vec<Tree>),
}
use Tree::{Leaf, Tuple};

fn flat(t: &Tree) -> String {
    match t {
        Leaf(v) => v.to_string(),
        Tuple(kids) => format!("({})", kids.iter().map(flat).collect::<Vec<_>>().join(", ")),
    }
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
fn pprint(t: &Tree, indent: usize) -> String {
    match t {
        Leaf(v) => v.to_string(),
        Tuple(kids) => {
            let sep = format!(",\n{}", " ".repeat(indent + 1));
            let parts: Vec<String> = kids.iter().map(|k| pprint(k, indent + 1)).collect();
            format!("({})", parts.join(&sep))
        }
    }
}

fn main() {
    let l = Leaf;
    let trees = vec![
        Tuple(vec![l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8)]),
        Tuple(vec![
            l(1),
            Tuple(vec![
                Tuple(vec![l(2), l(3)]),
                Tuple(vec![l(4), Tuple(vec![l(5), Tuple(vec![Tuple(vec![l(6), l(7)]), l(8)])])]),
            ]),
        ]),
        Tuple(vec![Tuple(vec![Tuple(vec![Tuple(vec![l(1), l(2)]), l(3)]), l(4)]), l(5), l(6), l(7), l(8)]),
    ];
    for tree in &trees {
        println!("\nTree {} can be pprint'd as:", flat(tree));
        println!("{}", pprint(tree, 0));
    }
}
