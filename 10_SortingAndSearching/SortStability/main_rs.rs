---
[dependencies]
---
// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    // We use a Vec of &str (string slices) for static data
    let country_city = vec![
        ("UK", "London"),
        ("US", "New York"),
        ("US", "Birmingham"),
        ("UK", "Birmingham"),
    ];

    println!("Original:");
    for (country, city) in &country_city {
        println!("{} {}", country, city);
    }

    // Sort by city (the second element in the tuple)
    // .clone() is used here to create a new vector just like Python's sorted()
    let mut city_sorted = country_city.clone();
    city_sorted.sort_by_key(|k| k.1);

    println!("\nWhen sorted by city:");
    for (country, city) in &city_sorted {
        println!("{} {}", country, city);
    }

    // Sort by country (the first element in the tuple)
    let mut country_sorted = country_city.clone();
    country_sorted.sort_by_key(|k| k.0);

    println!("\nWhen sorted by country:");
    for (country, city) in &country_sorted {
        println!("{} {}", country, city);
    }
}
