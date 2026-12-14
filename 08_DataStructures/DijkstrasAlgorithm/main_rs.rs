---
[dependencies]
---
// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the graph is directed as the task specifies (the reverse edges were removed), and the path prints as a Python-style list.

use std::collections::{BinaryHeap, HashMap, HashSet};
use std::cmp::Ordering;

#[derive(Copy, Clone, Eq, PartialEq)]
struct State {
    cost: usize,
    position: &'static str,
}

// Manually implement Ord so we have a min-heap
impl Ord for State {
    fn cmp(&self, other: &Self) -> Ordering {
        other.cost.cmp(&self.cost)
            .then_with(|| self.position.cmp(&other.position))
    }
}

impl PartialOrd for State {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

struct Graph {
    neighbors: HashMap<&'static str, Vec<(&'static str, usize)>>,
    vertices: HashSet<&'static str>,
}

impl Graph {
    fn new(edges: Vec<(&'static str, &'static str, usize)>) -> Self {
        let mut neighbors = HashMap::new();
        let mut vertices = HashSet::new();

        for (start, end, cost) in edges {
            vertices.insert(start);
            vertices.insert(end);
            neighbors.entry(start).or_insert(Vec::new()).push((end, cost));
        }

        Graph { neighbors, vertices }
    }

    fn dijkstra(&self, source: &'static str, dest: &'static str) -> Vec<&'static str> {
        let mut dist: HashMap<&str, usize> = self.vertices.iter()
            .map(|&v| (v, usize::MAX)).collect();
        let mut previous: HashMap<&str, Option<&str>> = self.vertices.iter()
            .map(|&v| (v, None)).collect();
        let mut pq = BinaryHeap::new();

        dist.insert(source, 0);
        pq.push(State { cost: 0, position: source });

        while let Some(State { cost, position }) = pq.pop() {
            if position == dest { break; }
            if cost > *dist.get(position).unwrap_or(&usize::MAX) { continue; }

            if let Some(neighbors) = self.neighbors.get(position) {
                for (next_node, edge_cost) in neighbors {
                    let next_dist = cost + edge_cost;
                    if next_dist < *dist.get(next_node).unwrap_or(&usize::MAX) {
                        dist.insert(next_node, next_dist);
                        previous.insert(next_node, Some(position));
                        pq.push(State { cost: next_dist, position: next_node });
                    }
                }
            }
        }

        // Reconstruct path
        let mut path = Vec::new();
        let mut curr = Some(dest);
        while let Some(node) = curr {
            path.push(node);
            curr = *previous.get(node).unwrap_or(&None);
        }
        path.reverse();
        path
    }
}

fn main() {
    let graph = Graph::new(vec![
        ("a", "b", 7),
        ("a", "c", 9),
        ("a", "f", 14),
        ("b", "c", 10),
        ("b", "d", 15),
        ("c", "d", 11),
        ("c", "f", 2),
        ("d", "e", 6),
        ("e", "f", 9),
    ]);

    let path = graph.dijkstra("a", "e");
    let quoted: Vec<String> = path.iter().map(|s| format!("'{}'", s)).collect();
    println!("[{}]", quoted.join(", "));
}
