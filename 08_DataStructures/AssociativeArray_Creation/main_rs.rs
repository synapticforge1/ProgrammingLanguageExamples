---
[dependencies]
indexmap = "2.0"
---
// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// You would add `indexmap = "2.0"` to your [dependencies] in Cargo.toml
use indexmap::IndexMap;

#[derive(Debug)]
struct Triple {
    gold: u32,
    silver: u32,
    bronze: u32,
}

fn main() {
    // IndexMap preserves the insertion order
    let mut olympic_medals: IndexMap<&str, Triple> = IndexMap::new();

    olympic_medals.insert(
        "United States",
        Triple {
            gold: 1072,
            silver: 859,
            bronze: 749,
        },
    );
    olympic_medals.insert(
        "Soviet Union",
        Triple {
            gold: 473,
            silver: 376,
            bronze: 355,
        },
    );
    olympic_medals.insert(
        "Great Britain",
        Triple {
            gold: 246,
            silver: 276,
            bronze: 284,
        },
    );
    olympic_medals.insert(
        "Germany",
        Triple {
            gold: 252,
            silver: 260,
            bronze: 270,
        },
    );

    for (country, medals) in &olympic_medals {
        println!(
            "{}: Triple(gold={}, silver={}, bronze={})",
            country, medals.gold, medals.silver, medals.bronze
        );
    }
}
