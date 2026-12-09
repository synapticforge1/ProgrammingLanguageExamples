---
[dependencies]
---
// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Not derived from the Rosetta Code Rust solution: the previous version here used petgraph with HashMap iteration (non-deterministic output); replaced by a deterministic level-by-level Kahn sort, pending the owner's decision. See ATTRIBUTION.md.
use std::collections::BTreeMap;
use std::collections::BTreeSet;

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns None when the dependencies cannot be ordered.
fn levels(data: &[(&str, Vec<&str>)]) -> Option<Vec<Vec<String>>> {
    let mut deps: BTreeMap<String, BTreeSet<String>> = BTreeMap::new();
    for (lib, ds) in data {
        deps.entry(lib.to_string()).or_default();
        for d in ds {
            if d != lib {
                // ignore self dependencies
                deps.get_mut(*lib).unwrap().insert(d.to_string());
                deps.entry(d.to_string()).or_default();
            }
        }
    }
    let mut done: BTreeSet<String> = BTreeSet::new();
    let mut result = Vec::new();
    while done.len() < deps.len() {
        // BTreeMap iterates in key order, so each level is already sorted
        let ready: Vec<String> = deps
            .iter()
            .filter(|(k, s)| !done.contains(*k) && s.iter().all(|d| done.contains(d)))
            .map(|(k, _)| k.clone())
            .collect();
        if ready.is_empty() {
            return None;
        }
        done.extend(ready.iter().cloned());
        result.push(ready);
    }
    Some(result)
}

fn data(dw01_extra: Option<&'static str>) -> Vec<(&'static str, Vec<&'static str>)> {
    let mut dw01 = vec!["ieee", "dw01", "dware", "gtech"];
    dw01.extend(dw01_extra);
    vec![
        ("des_system_lib", vec!["std", "synopsys", "std_cell_lib", "des_system_lib", "dw02", "dw01", "ramlib", "ieee"]),
        ("dw01", dw01),
        ("dw02", vec!["ieee", "dw02", "dware"]),
        ("dw03", vec!["std", "synopsys", "dware", "dw03", "dw02", "dw01", "ieee", "gtech"]),
        ("dw04", vec!["dw04", "ieee", "dw01", "dware", "gtech"]),
        ("dw05", vec!["dw05", "ieee", "dware"]),
        ("dw06", vec!["dw06", "ieee", "dware"]),
        ("dw07", vec!["ieee", "dware"]),
        ("dware", vec!["ieee", "dware"]),
        ("gtech", vec!["ieee", "gtech"]),
        ("ramlib", vec!["std", "ieee"]),
        ("std_cell_lib", vec!["ieee", "std_cell_lib"]),
        ("synopsys", vec![]),
    ]
}

fn main() {
    println!("Compile order, one dependency level per line:");
    for (i, level) in levels(&data(None)).unwrap().iter().enumerate() {
        println!("{}: {}", i + 1, level.join(" "));
    }
    println!("\nWith dw04 added to the dependencies of dw01:");
    match levels(&data(Some("dw04"))) {
        Some(_) => println!("orderable"),
        None => println!("unorderable: dependency cycle detected"),
    }
}
