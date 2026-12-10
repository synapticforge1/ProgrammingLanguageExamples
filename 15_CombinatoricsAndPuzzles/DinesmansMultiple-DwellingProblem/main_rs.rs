---
[dependencies]
itertools = "0.12.0"
---
// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
use itertools::Itertools;

fn main() {
    for p in (1..6).permutations(5) {
        let baker: i32 = p[0];
        let cooper: i32 = p[1];
        let fletcher: i32 = p[2];
        let miller: i32 = p[3];
        let smith: i32 = p[4];
        if baker != 5 && cooper != 1 && fletcher != 1 && fletcher != 5 && cooper < miller &&
           (smith - fletcher).abs() > 1 && (cooper - fletcher).abs() > 1 {
            println!("Baker {baker}");
            println!("Cooper {cooper}");
            println!("Fletcher {fletcher}");
            println!("Miller {miller}");
            println!("Smith {smith}");
            break;
        }
    }
}
