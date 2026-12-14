// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder (a delta_bearing program); replaced with the Rosetta Code Tree datastructures solution.
#[derive(Debug, Clone, PartialEq)]
pub struct NestTree {
    name: String,
    children: Vec<NestTree>,
}

impl NestTree {
    pub fn new(name: &str) -> Self {
        NestTree {
            name: name.to_string(),
            children: Vec::new(),
        }
    }

    pub fn add_child(&mut self, name: &str) {
        self.children.push(NestTree::new(name));
    }

    pub fn get_child_mut(&mut self, index: usize) -> Option<&mut NestTree> {
        self.children.get_mut(index)
    }

    pub fn name(&self) -> &str {
        &self.name
    }

    pub fn children(&self) -> &[NestTree] {
        &self.children
    }

    pub fn equals(&self, other: &NestTree) -> bool {
        self == other
    }

    // Python repr of the nest form: ('name', [child, ...])
    fn repr(&self) -> String {
        format!("('{}', {})", self.name, repr_list(&self.children))
    }

    // pprint with width 25: break what does not fit
    pub fn pprint(&self, indent: usize, allow: usize) -> String {
        let r = self.repr();
        if r.len() + indent + allow <= 25 {
            return r;
        }
        format!(
            "('{}',\n{}{})",
            self.name,
            " ".repeat(indent + 1),
            pprint_list(&self.children, indent + 1, allow + 1)
        )
    }
}

fn repr_list(children: &[NestTree]) -> String {
    let parts: Vec<String> = children.iter().map(|c| c.repr()).collect();
    format!("[{}]", parts.join(", "))
}

fn pprint_list(children: &[NestTree], indent: usize, allow: usize) -> String {
    let r = repr_list(children);
    if r.len() + indent + allow <= 25 {
        return r;
    }
    let last = children.len() - 1;
    let parts: Vec<String> = children
        .iter()
        .enumerate()
        .map(|(i, c)| c.pprint(indent + 1, if i == last { allow + 1 } else { 1 }))
        .collect();
    format!("[{}]", parts.join(&format!(",\n{}", " ".repeat(indent + 1))))
}

pub struct IndentTree {
    items: Vec<(i32, String)>,
}

impl IndentTree {
    pub fn new(nest: &NestTree) -> Self {
        let mut items = Vec::new();
        items.push((0, nest.name().to_string()));

        let mut indent_tree = IndentTree { items };
        indent_tree.from_nest(nest, 0);
        indent_tree
    }

    fn from_nest(&mut self, nest: &NestTree, level: i32) {
        for child in nest.children() {
            self.items.push((level + 1, child.name().to_string()));
            self.from_nest(child, level + 1);
        }
    }

    pub fn print(&self) {
        let items: Vec<String> = self
            .items
            .iter()
            .map(|(level, name)| format!("({}, '{}')", level, name))
            .collect();
        let r = format!("[{}]", items.join(", "));
        if r.len() <= 25 {
            println!("{}", r);
        } else {
            println!("[{}]", items.join(",\n "));
        }
    }

    pub fn to_nest(&self) -> NestTree {
        let mut nest = NestTree::new(&self.items[0].1);
        self.to_nest_recursive(&mut nest, 1, 0);
        nest
    }

    fn to_nest_recursive(&self, nest: &mut NestTree, mut pos: usize, level: i32) -> usize {
        while pos < self.items.len() && self.items[pos].0 == level + 1 {
            nest.add_child(&self.items[pos].1);
            let child_index = nest.children().len() - 1;
            if let Some(child) = nest.get_child_mut(child_index) {
                pos = self.to_nest_recursive(child, pos + 1, level + 1);
            } else {
                pos += 1;
            }
        }
        pos
    }
}

fn main() {
    let mut n = NestTree::new("RosettaCode");

    // Add children
    n.add_child("rocks");
    n.add_child("mocks");

    // Access children by index to avoid borrowing issues
    if let Some(child1) = n.get_child_mut(0) {
        child1.add_child("code");
        child1.add_child("comparison");
        child1.add_child("wiki");
    }

    if let Some(child2) = n.get_child_mut(1) {
        child2.add_child("trolling");
    }

    println!("Start Nest format:");
    println!("{}", n.pprint(0, 0));

    let i = IndentTree::new(&n);
    println!("\n... To Indent format:");
    i.print();

    let n2 = i.to_nest();
    println!("\n... To Nest format:");
    println!("{}", n2.pprint(0, 0));

    if !n.equals(&n2) {
        println!("Whoops round-trip issues");
    }
}
