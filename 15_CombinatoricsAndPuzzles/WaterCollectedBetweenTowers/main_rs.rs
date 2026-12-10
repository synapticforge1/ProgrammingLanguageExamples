---
[dependencies]
---
// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::cmp;

fn water_collected(tower: &[i32]) -> i32 {
    let n = tower.len();
    if n == 0 {
        return 0;
    }

    let mut highest_left = vec![0; n];
    let mut highest_right = vec![0; n];

    // Build highest_left
    for i in 1..n {
        highest_left[i] = cmp::max(highest_left[i - 1], tower[i - 1]);
    }

    // Build highest_right
    for i in (0..n - 1).rev() {
        highest_right[i] = cmp::max(highest_right[i + 1], tower[i + 1]);
    }

    let water_level: Vec<i32> = tower
        .iter()
        .enumerate()
        .map(|(i, &height)| cmp::max(cmp::min(highest_left[i], highest_right[i]) - height, 0))
        .collect();

    let total_water: i32 = water_level.iter().sum();

    println!("highest_left:   {:?}", highest_left);
    println!("highest_right:  {:?}", highest_right);
    println!("water_level:    {:?}", water_level);
    println!("tower_level:    {:?}", tower);
    println!("total_water:    {}\n", total_water);

    total_water
}

fn main() {
    let towers = vec![
        vec![1, 5, 3, 7, 2],
        vec![5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
        vec![2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
        vec![5, 5, 5, 5],
        vec![5, 6, 7, 8],
        vec![8, 7, 7, 6],
        vec![6, 7, 10, 7, 6],
    ];

    for t in towers {
        water_collected(&t);
    }
}
