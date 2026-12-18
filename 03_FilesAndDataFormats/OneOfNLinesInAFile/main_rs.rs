// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the shared Park-Miller minstd generator (state starts at 1, state * 48271 mod 2147483647) replaces the language RNG, so every language prints the same counts.

/// Park-Miller "minstd" generator, the same in every language: state starts at 1.
struct Minstd {
    state: u64,
}

impl Minstd {
    fn new() -> Self {
        Minstd { state: 1 }
    }

    /// A value in 0..n (n == 1 draws nothing).
    fn randrange(&mut self, n: usize) -> usize {
        if n == 1 {
            return 0;
        }
        self.state = self.state * 48271 % 2147483647;
        (self.state % n as u64) as usize
    }
}

/// Selects one element from an iterator with uniform probability 1/n.
fn one_of_n<I, T>(rng: &mut Minstd, lines: I) -> Option<T>
where
    I: IntoIterator<Item = T>,
{
    let mut choice = None;

    for (i, line) in lines.into_iter().enumerate() {
        // randrange(i + 1) == 0 is the 1/(i+1) chance of replacing the choice
        if rng.randrange(i + 1) == 0 {
            choice = Some(line);
        }
    }
    choice
}

/// Tests the distribution of the one_of_n selection.
fn one_of_n_test(n: usize, trials: usize) -> Vec<usize> {
    let mut rng = Minstd::new();
    let mut bins = vec![0; n];
    if n > 0 {
        for _ in 0..trials {
            if let Some(selected) = one_of_n(&mut rng, 0..n) {
                bins[selected] += 1;
            }
        }
    }
    bins
}

fn main() {
    let n = 10;
    let trials = 1_000_000;
    let results = one_of_n_test(n, trials);

    println!("{:?}", results);
}
