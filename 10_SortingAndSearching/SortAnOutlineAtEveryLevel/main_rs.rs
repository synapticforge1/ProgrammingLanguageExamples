---
[dependencies]
---
// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::rc::Rc;
use std::cell::RefCell;
use std::fmt;

#[allow(dead_code)]
#[derive(Debug, PartialEq, Clone, Copy)]
enum Sort { Ascending, Descending }

struct OutlineEntry {
    text: String,
    level: usize,
    children: Vec<Rc<RefCell<OutlineEntry>>>,
}

impl OutlineEntry {
    fn new(text: &str, level: usize) -> Rc<RefCell<Self>> {
        Rc::new(RefCell::new(Self {
            text: text.to_string(),
            level,
            children: Vec::new(),
        }))
    }

    // Mirroring Python sort logic
    fn sort(entry: Rc<RefCell<Self>>, sort_type: Sort, level: usize) {
        let mut eb = entry.borrow_mut();
        for child in &eb.children {
            Self::sort(Rc::clone(child), sort_type, level);
        }
        if level == 0 || level == eb.level {
            eb.children.sort_by(|a, b| {
                let (at, bt) = (a.borrow().text.clone(), b.borrow().text.clone());
                if sort_type == Sort::Ascending { at.cmp(&bt) } else { bt.cmp(&at) }
            });
        }
    }

    // Mirroring Python to_string: base_indent * self.level + self.text + "\n"
    fn to_string_recursive(&self, base_indent: &str) -> String {
        let mut result = format!("{}{}\n", base_indent.repeat(self.level), self.text);
        for child in &self.children {
            result.push_str(&child.borrow().to_string_recursive(base_indent));
        }
        result
    }
}

struct Outline {
    root: Rc<RefCell<OutlineEntry>>,
    base_indent: String,
}

impl Outline {
    fn sort(&mut self, sort_type: Sort) -> &Self {
        OutlineEntry::sort(Rc::clone(&self.root), sort_type, 0);
        self
    }
}

impl fmt::Display for Outline {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "{}", self.root.borrow().to_string_recursive(&self.base_indent))
    }
}

// Mirroring Python split_line exactly
fn split_line(line: &str) -> (&str, &str) {
    let i = line.find(|c: char| !matches!(c, ' ' | '\t')).unwrap_or(line.len());
    (&line[..i], if line[i..].is_empty() { " " } else { &line[i..] })
}

fn parent_index_func(children: &[Rc<RefCell<OutlineEntry>>], parent_level: usize) -> usize {
    for i in (0..children.len()).rev() {
        if children[i].borrow().level == parent_level {
            return i;
        }
    }
    0
}

fn initialise_outline(text: &str) -> Result<Outline, String> {
    let root = OutlineEntry::new("", 0);
    let mut children_pool = vec![Rc::clone(&root)];
    let lines: Vec<&str> = text.split('\n').collect(); // Python split("\n")

    let mut first_indent = "    ";
    for line in &lines {
        let (indent, content) = split_line(line);
        if !indent.is_empty() && content.trim() != "" {
            if indent.contains(' ') && indent.contains('\t') {
                return Err("Mixed tabs and spaces are not allowed".into());
            }
            first_indent = indent;
            break;
        }
    }

    let mut parent_idx = 0;
    let mut prev_indent_count = 0;

    for (i, line) in lines.iter().enumerate() {
        let (blank, content) = split_line(line);
        
        // Manual mixed check for first bad outline case
        if blank.contains(' ') && blank.contains('\t') {
             return Err("Mixed tabs and spaces are not allowed".into());
        }

        let current_indent_count = blank.len() / first_indent.len();

        if current_indent_count * first_indent.len() != blank.len() {
            return Err(format!("Invalid indentation on line {}", i));
        }

        if current_indent_count > prev_indent_count {
            parent_idx = i; // parent_index = i from Python
        } else if current_indent_count < prev_indent_count {
            parent_idx = parent_index_func(&children_pool, current_indent_count);
        }
        prev_indent_count = current_indent_count;

        let entry = OutlineEntry::new(content, current_indent_count + 1);
        children_pool[parent_idx].borrow_mut().children.push(Rc::clone(&entry));
        children_pool.push(entry);
    }
    Ok(Outline { root, base_indent: first_indent.to_string() })
}

fn main() {
    let space_input = "\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon";
    let tab_input = "\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon";

    if let Ok(mut o) = initialise_outline(space_input) {
        println!("Given the text containing spaces: {}", o);
        println!("The ascending sorted text is: {}", o.sort(Sort::Ascending));
        println!("The descending sorted text is: {}", o.sort(Sort::Descending));
    }

    if let Ok(mut o) = initialise_outline(tab_input) {
        println!("Given the text containing tabs: {}", o);
        println!("The ascending sorted text is: {}", o.sort(Sort::Ascending));
        println!("The descending sorted text is: {}", o.sort(Sort::Descending));
    }

    println!("Trying to parse the first bad outline:");
    let bad1 = "\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu";
    if let Err(e) = initialise_outline(bad1) { println!("Error: {}", e); }

    println!("Trying to parse the second bad outline:");
    let bad2 = "\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon";
    if let Err(e) = initialise_outline(bad2) { println!("Error: {}", e); }
}