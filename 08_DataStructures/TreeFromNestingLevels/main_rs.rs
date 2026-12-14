// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder (a delta_bearing program); replaced with a Tree from nesting levels example.
// Python's pprint (width 9) is reproduced by format().
enum Node {
    Leaf(i32),
    List(Vec<Node>),
}

// Python's to_tree: returns the index reached and the list built.
fn to_tree(x: &[i32], mut index: usize, depth: i32) -> (usize, Node) {
    let mut so_far = Vec::new();
    while index < x.len() {
        let this = x[index];
        if this == depth {
            so_far.push(Node::Leaf(this));
        } else if this > depth {
            let (i, deeper) = to_tree(x, index, depth + 1);
            index = i;
            so_far.push(deeper);
        } else {
            index -= 1;
            break;
        }
        index += 1;
    }
    (index, Node::List(so_far))
}

fn repr(n: &Node) -> String {
    match n {
        Node::Leaf(v) => v.to_string(),
        Node::List(items) => format!("[{}]", items.iter().map(repr).collect::<Vec<_>>().join(", ")),
    }
}

// pprint's _format with width 9
fn format(n: &Node, indent: usize, allow: usize, out: &mut String) {
    let r = repr(n);
    match n {
        Node::List(items) if !items.is_empty() && r.len() + indent + allow > 9 => {
            out.push('[');
            for (i, e) in items.iter().enumerate() {
                if i > 0 {
                    out.push_str(",\n");
                    out.push_str(&" ".repeat(indent + 1));
                }
                let a = if i == items.len() - 1 { allow + 1 } else { 1 };
                format(e, indent + 1, a, out);
            }
            out.push(']');
        }
        _ => out.push_str(&r),
    }
}

fn main() {
    let exercises: Vec<Vec<i32>> = vec![
        vec![],
        vec![1, 2, 4],
        vec![3, 1, 3, 1],
        vec![1, 2, 3, 1],
        vec![3, 2, 1, 3],
        vec![3, 3, 3, 1, 1, 3, 3, 3],
    ];
    for flat in &exercises {
        let (_, nest) = to_tree(flat, 0, 1);
        let flat_node = Node::List(flat.iter().map(|&v| Node::Leaf(v)).collect());
        println!("{} NESTS TO: {}", repr(&flat_node), repr(&nest));
        let mut text = String::new();
        format(&nest, 0, 0, &mut text);
        println!(" OR {}\n", text.replace('\n', "\n    "));
    }
}
