---
[dependencies]
---
// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): each edge set prints sorted as {(1, 7), ...} (a HashSet prints in random order) and the perimeter is a list with spaces.
use std::collections::HashSet;

/// Checks if two perimeters are equal by rotation or reflection.
fn perim_equal(p1: &[i32], p2: &[i32]) -> bool {
    // Cheap tests first
    if p1.len() != p2.len() {
        return false;
    }

    let set1: HashSet<_> = p1.iter().cloned().collect();
    let set2: HashSet<_> = p2.iter().cloned().collect();
    if set1 != set2 {
        return false;
    }

    let len = p1.len();
    
    // Check rotations
    let check_rotations = |target: &[i32]| -> bool {
        for n in 0..len {
            let rotated: Vec<i32> = p1[n..].iter().chain(&p1[..n]).cloned().collect();
            if rotated == target {
                return true;
            }
        }
        false
    };

    if check_rotations(p2) {
        return true;
    }

    // Check reflections (reversed)
    let p2_rev: Vec<i32> = p2.iter().rev().cloned().collect();
    check_rotations(&p2_rev)
}

/// Converts a set of edges (tuples) into a ordered perimeter sequence.
fn edge_to_periphery(e: &HashSet<(i32, i32)>) -> Result<Vec<i32>, String> {
    if e.is_empty() {
        return Ok(vec![]);
    }

    let mut edges: Vec<(i32, i32)> = e.iter().cloned().collect();
    edges.sort(); // Sorting to match Python's pop(0) behavior on sorted edges

    let first_edge = edges.remove(0);
    let mut p = vec![first_edge.0, first_edge.1];
    let mut last = p[p.len() - 1];

    while !edges.is_empty() {
        let mut found = false;
        for i in 0..edges.len() {
            let (u, v) = edges[i];
            if u == last {
                p.push(v);
                last = v;
                edges.remove(i);
                found = true;
                break;
            } else if v == last {
                p.push(u);
                last = u;
                edges.remove(i);
                found = true;
                break;
            }
        }

        if !found {
            return Err(">>>Error! Invalid edge format<<<".to_string());
        }
    }

    // Return all but the last element (to match Python's p[:-1])
    p.pop();
    Ok(p)
}

fn main() {
    println!("Perimeter format equality checks:");
    
    let checks = vec![
        (("Q", vec![8, 1, 3]), ("R", vec![1, 3, 8])),
        (("U", vec![18, 8, 14, 10, 12, 17, 19]), ("V", vec![8, 14, 10, 12, 17, 19, 18])),
    ];

    for (a, b) in checks {
        let eq = if perim_equal(&a.1, &b.1) { "==" } else { "!=" };
        println!("  {} {} {}", a.0, eq, b.0);
    }

    println!("\nEdge to perimeter format translations:");

    let mut edge_d = std::collections::BTreeMap::new();
    edge_d.insert("E", vec![(1, 11), (7, 11), (1, 7)]);
    edge_d.insert("F", vec![(11, 23), (1, 17), (17, 23), (1, 11)]);
    edge_d.insert("G", vec![(8, 14), (17, 19), (10, 12), (10, 14), (12, 17), (8, 18), (18, 19)]);
    edge_d.insert("H", vec![(1, 3), (9, 11), (3, 11), (1, 11)]);

    for (name, edges_vec) in edge_d {
        let edges_set: HashSet<(i32, i32)> = edges_vec.into_iter().collect();
        let mut sorted: Vec<(i32, i32)> = edges_set.iter().cloned().collect();
        sorted.sort();
        let shown: Vec<String> = sorted.iter().map(|(a, b)| format!("({}, {})", a, b)).collect();
        print!("  {}: {{{}}}", name, shown.join(", "));
        match edge_to_periphery(&edges_set) {
            Ok(p) => println!("\n     -> {:?}", p),
            Err(e) => println!("\n     -> {}", e),
        }
    }
}