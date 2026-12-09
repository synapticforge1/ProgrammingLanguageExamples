// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for the removed rand crate API (the original needs an external crate). See ATTRIBUTION.md.
// The original uses the external `rand` crate; this version carries a tiny LCG instead
// so that it builds with no dependencies.
struct Rng(u64);

impl Rng {
    fn next(&mut self) -> usize {
        self.0 = (self.0 * 1664525 + 1013904223) % 4294967296;
        (self.0 >> 16) as usize
    }

    fn shuffle<T>(&mut self, coll: &mut [T]) {
        for i in (1..coll.len()).rev() {
            let j = self.next() % (i + 1);
            coll.swap(i, j);
        }
    }
}

fn bogosort_by<T, F>(order: F, coll: &mut [T])
    where F: Fn(&T, &T) -> bool
{
    let mut rng = Rng(12345);
    while !is_sorted_by(&order, coll) {
        rng.shuffle(coll);
    }
}

#[inline]
fn is_sorted_by<T, F>(order: F, coll: &[T]) -> bool
    where F: Fn(&T, &T) -> bool,
{
    coll[..].iter().zip(&coll[1..]).all(|(x, y)| order(x, y))
}

fn show(a: &[i32]) {
    let s: Vec<String> = a.iter().map(|v| v.to_string()).collect();
    println!("{}", s.join(" "));
}

fn main() {
    let mut testlist = [4, 2, 5, 1, 3, 2];
    show(&testlist);
    bogosort_by(|x, y| x <= y, &mut testlist);
    show(&testlist);
}
