---
[dependencies]
---
// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn gcd(mut a: u128, mut b: u128) -> u128 {
    while b != 0 {
        let t = b;
        b = a % b;
        a = t;
    }
    a
}

fn comb(n: u128, mut k: u128) -> u128 {
    if k > n - k {
        k = n - k;  // Symmetry: C(n,k) = C(n, n-k)
    }
    if k == 0 {
        return 1;
    }

    let mut result: u128 = 1;
    for i in 1..=k {
        let mut num = n - k + i;
        let mut den = i;

        // Reduce num/den by their gcd first
        let g = gcd(num, den);
        num /= g;
        den /= g;

        // Now multiply and divide (integer division is exact here)
        result *= num;
        result /= den;
    }
    result
}

fn perm(n: u128, k: u128) -> u128 {
    if k == 0 {
        return 1;
    }
    let mut result: u128 = 1;
    for i in 0..k {
        result *= n - i;
    }
    result
}

fn main() {
    const P: u128 = 12;
    const C: u128 = 60;

    let mut j = 1;
    while j < P {
        println!("P({:?},{:?}) = {}", P as f64, j as f64, perm(P, j));
        j += 1;
    }

    let mut k = 10;
    while k < C {
        println!("C({:?},{:?}) = {}", C as f64, k as f64, comb(C, k));
        k += 10;
    }
}
