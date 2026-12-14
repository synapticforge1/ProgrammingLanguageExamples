// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
type Link<T> = Option<Box<Node<T>>>; // Type alias

pub struct List<T> {
    // User-facing interface for list
    head: Link<T>,
}

struct Node<T> {
    // Private implementation of Node
    elem: T,
    next: Link<T>,
}

impl<T> List<T> {
    pub fn new() -> Self {
        List { head: None }
    }

    pub fn push(&mut self, elem: T) {
        let new_node = Box::new(Node {
            elem: elem,
            next: self.head.take(),
        });
        self.head = Some(new_node);
    }

    // Insert elem into the list following the first element equal to `at`.
    pub fn insert_after(&mut self, at: &T, elem: T) -> bool
    where
        T: PartialEq,
    {
        let mut cur = &mut self.head;
        while let Some(node) = cur {
            if node.elem == *at {
                node.next = Some(Box::new(Node { elem, next: node.next.take() }));
                return true;
            }
            cur = &mut node.next;
        }
        false
    }
}

impl<T: std::fmt::Display> List<T> {
    pub fn show(&self) {
        let mut parts: Vec<String> = Vec::new();
        let mut cur = &self.head;
        while let Some(node) = cur {
            parts.push(node.elem.to_string());
            cur = &node.next;
        }
        println!("{}", parts.join(" -> "));
    }
}

fn main() {
    let mut list = List::new();
    list.push('B');
    list.push('A'); // A -> B
    list.show();
    list.insert_after(&'A', 'C'); // A -> C -> B
    list.show();
    list.insert_after(&'B', 'D'); // A -> C -> B -> D
    list.show();
}
