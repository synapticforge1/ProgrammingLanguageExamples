// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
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
    #[inline]
    pub fn new() -> Self {
        // List constructor
        List { head: None }
    }

    pub fn push_back(&mut self, elem: T) {
        let mut cur = &mut self.head;
        while let Some(node) = cur {
            cur = &mut node.next;
        }
        *cur = Some(Box::new(Node { elem, next: None }));
    }

    pub fn second_mut(&mut self) -> Option<&mut T> {
        self.head.as_mut()?.next.as_mut().map(|n| &mut n.elem)
    }

    pub fn unlink_second(&mut self) {
        if let Some(first) = self.head.as_mut() {
            if let Some(second) = first.next.take() {
                first.next = second.next;
            }
        }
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
    for n in [1, 2, 3] {
        list.push_back(n);
    }
    list.show();
    *list.second_mut().unwrap() = 20; // the data member is mutable
    list.show();
    list.unlink_second(); // so is the link: unlink the middle element
    list.show();
}
