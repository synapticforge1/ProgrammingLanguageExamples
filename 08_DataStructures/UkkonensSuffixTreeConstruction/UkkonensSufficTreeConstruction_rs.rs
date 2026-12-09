use std::cmp::min;
use std::collections::HashMap;
use std::time::Instant;

const MAX_CHAR: usize = 128;

#[derive(PartialEq)]
struct Node {
    children: [Option<Box<Node>>; MAX_CHAR],
    suffix_link: Option<Box<Node>>,
    start: i32,
    end: Option<i32>,
    suffix_index: i32,
}

impl Node {
    fn new(start: i32, end: Option<i32>) -> Self {
        Node {
            children: Default::default(),
            suffix_link: None,
            start,
            end,
            suffix_index: -1,
        }
    }
}

fn edge_length(n: &Node) -> i32 {
    if n.suffix_link.is_none() {
        return 0;
    }
    let n = n.suffix_link.as_ref().unwrap();
    n.end.unwrap() - n.start + 1
}

fn walk_down(curr_node: &mut Node, active_length: &mut i32, active_edge: &mut i32) -> bool {
    if *active_length >= edge_length(curr_node) {
        *active_edge += edge_length(curr_node);
        *active_length -= edge_length(curr_node);
        return true;
    }
    false
}

fn extend_suffix_tree(pos: i32, root: &mut Node, last_new_node: &mut Option<Box<Node>>, active_node: &mut Node, active_edge: &mut i32, active_length: &mut i32, remaining_suffix_count: &mut i32, leaf_end: &mut i32, size: &mut i32, text: &Vec<char>) {
    *leaf_end = pos;
    *remaining_suffix_count += 1;
    *last_new_node = None;
    while *remaining_suffix_count > 0 {
        if *active_length == 0 {
            *active_edge = pos;
        }
        if active_node.children[text[*active_edge] as usize].is_none() {
            active_node.children[text[*active_edge] as usize] = Some(Box::new(Node::new(pos, Some(leaf_end))));
            if last_new_node.is_some() {
                last_new_node.as_mut().unwrap().suffix_link = Some(Box::new(*active_node));
                *last_new_node = None;
            }
        } else {
            let next = active_node.children[text[*active_edge] as usize].as_mut().unwrap();
            if walk_down(next, active_length, active_edge) {
                continue;
            }
            if text[next.start as usize + *active_length as usize] == text[pos as usize] {
                if last_new_node.is_some() && active_node != root {
                    last_new_node.as_mut().unwrap().suffix_link = Some(Box::new(*active_node));
                    *last_new_node = None;
                }
                *active_length += 1;
                break;
            }
            let temp = next.start + *active_length - 1;
            let split_end = temp;
            let split = Box::new(Node::new(next.start, Some(split_end)));
            active_node.children[text[*active_edge] as usize] = Some(split);
            split.children[text[pos as usize] as usize] = Some(Box::new(Node::new(pos, Some(leaf_end))));
            next.start += *active_length;
            split.children[text[next.start as usize] as usize] = Some(Box::new(*next));
            if last_new_node.is_some() {
                last_new_node.as_mut().unwrap().suffix_link = Some(split);
            }
            *last_new_node = Some(split);
        }
        *remaining_suffix_count -= 1;
        if active_node == root && *active_length > 0 {
            *active_length -= 1;
            *active_edge = pos - *remaining_suffix_count + 1;
        } else if active_node != root {
            active_node = active_node.suffix_link.as_ref().unwrap().as_ref();
        }
    }
}

fn set_suffix_index_by_dfs(n: &mut Node, label_height: i32, size: i32) {
    if n.start != -1 {
        n.suffix_index = size - label_height;
    }
    let mut leaf = 1;
    for i in 0..MAX_CHAR {
        if n.children[i].is_some() {
            leaf = 0;
            set_suffix_index_by_dfs(n.children[i].as_mut().unwrap().as_mut(), label_height + edge_length(n.children[i].as_ref().unwrap().as_ref()), size);
        }
    }
    if leaf == 1 {
        n.suffix_index = size - label_height;
    }
}

fn build_suffix_tree(text: &Vec<char>) -> Node {
    let size = text.len() as i32;
    let mut root = Node::new(-1, None);
    let mut active_node = &mut root;
    let mut last_new_node = None;
    let mut active_edge = -1;
    let mut active_length = 0;
    let mut remaining_suffix_count = 0;
    let mut leaf_end = -1;
    for i in 0..size {
        extend_suffix_tree(i, &mut root, &mut last_new_node, &mut active_node, &mut active_edge, &mut active_length, &mut remaining_suffix_count, &mut leaf_end, &mut size, &text);
    }
    let label_height = 0;
    set_suffix_index_by_dfs(&mut root, label_height, size);
    root
}

fn do_traversal(n: &Node, label_height: i32, max_height: &mut i32, substring_start_index: &mut i32) {
    if n.suffix_index == -1 {
        for i in 0..MAX_CHAR {
            if n.children[i].is_some() {
                do_traversal(n.children[i].as_ref().unwrap().as_ref(), label_height + edge_length(n.children[i].as_ref().unwrap().as_ref()), max_height, substring_start_index);
            }
        }
    } else if n.suffix_index > -1 && *max_height < label_height - edge_length(n) {
        *max_height = label_height - edge_length(n);
        *substring_start_index = n.suffix_index;
    }
}

fn get_longest_repeated_substring(s: &str, root: &Node, text: &Vec<char>) {
    let mut max_height = 0;
    let mut substring_start_index = 0;
    do_traversal(root, 0, &mut max_height, &mut substring_start_index);
    if s.is_empty() {
        print!("  {} is: ", text.iter().collect::<String>());
    } else {
        print!("  {} is: ", s);
    }
    let mut k = 0;
    while k < max_height {
        print!("{}", text[k as usize + substring_start_index as usize]);
        k += 1;
    }
    if k == 0 {
        print!("No repeated substring");
    }
    println!();
}

fn calculate_pi() -> String {
    let one = big::BigFloat::from(1);
    let two = big::BigFloat::from(2);
    let four = big::BigFloat::from(4);
    let prec = 325 * 1024;
    let mut a = big::BigFloat::with_prec(prec);
    let mut g = big::BigFloat::with_prec(prec);
    let mut t = big::BigFloat::with_prec(prec);
    let mut u = big::BigFloat::with_prec(prec);
    g.div(&a, t.sqrt(&two));
    let mut sum = big::BigFloat::default();
    let mut pow = big::BigFloat::from(2);
    while a.cmp(&g) != 0 {
        t.add(&a, &g);
        t.div(&t, &two);
        g.sqrt(&u.mul(&a, &g));
        a.set(&t);
        pow.mul(&pow, &two);
        t.sub(&t.mul(&a, &a), &u.mul(&g, &g));
        sum.add(&sum, &t.mul(&t, &pow));
    }
    t.mul(&a, &a);
    t.mul(&t, &four);
    let mut pi = t.div(&t, &u.sub(&one, &sum));
    pi.to_string()
}

fn main() {
    let tests = vec![
        "GEEKSFORGEEKS$",
        "AAAAAAAAAA$",
        "ABCDEFG$",
        "ABABABA$",
        "ATCGATCGA$",
        "banana$",
        "abcpqrabpqpq$",
        "pqrpqpqabab$",
    ];
    println!("Longest Repeated Substring in:\n");
    for test in tests {
        let text: Vec<char> = test.chars().collect();
        let root = build_suffix_tree(&text);
        get_longest_repeated_substring("", &root, &text);
    }
    println!();
    let pi = calculate_pi();
    let pi_str = &pi[2..];
    let numbers = vec![1e3 as usize, 1e4 as usize, 1e5 as usize];
    let mut max_char = 58;
    for number in numbers {
        let start = Instant::now();
        let text: Vec<char> = pi_str.chars().take(number).collect();
        let root = build_suffix_tree(&text);
        get_longest_repeated_substring(&format!("first {} d.p. of Pi", number), &root, &text);
        let elapsed = start.elapsed();
        println!("  (this took {:?})\n", elapsed);
    }
}


