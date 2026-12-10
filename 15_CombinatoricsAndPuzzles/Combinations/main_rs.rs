---
[dependencies]
---
// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Combinations {
    m: usize,
    n: usize,
    combination: Vec<usize>,
}

impl Combinations {
    fn new(m: usize, n: usize) -> Self {
        let mut comb = Combinations {
            m,
            n,
            combination: vec![0; m],
        };
        comb.generate(0);
        comb
    }

    fn generate(&mut self, k: usize) {
        if k >= self.m {
            println!("{}", self.combination.iter()
                .map(|x| x.to_string())
                .collect::<Vec<_>>()
                .join(" "));
        } else {
            for j in 0..self.n {
                if k == 0 || j > self.combination[k - 1] {
                    self.combination[k] = j;
                    self.generate(k + 1);
                }
            }
        }
    }
}

fn main() {
    Combinations::new(3, 5);
}
