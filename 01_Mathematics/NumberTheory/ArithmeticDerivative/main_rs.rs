---
[dependencies]
---
// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the stretch lines pad the exponent with a space, "D(10^ 1)" (format {m:2}), as main_py.py (the standard, D5) does; it was zero-padded "D(10^01)".
fn prime_factors(mut n: u64) -> Vec<u64> {
    let mut factors = Vec::new();

    if n < 2 {
        return factors;
    }

    while n % 2 == 0 {
        factors.push(2);
        n /= 2;
    }

    while n % 3 == 0 {
        factors.push(3);
        n /= 3;
    }

    while n % 5 == 0 {
        factors.push(5);
        n /= 5;
    }

    let inc = [4, 2, 4, 2, 4, 6, 2, 6];
    let mut k: u64 = 7;
    let mut i: usize = 0;

    while k.checked_mul(k).map_or(false, |sq| sq <= n) {
        if n % k == 0 {
            factors.push(k);
            n /= k;
        } else {
            k += inc[i];
            i = (i + 1) % 8;
        }
    }

    if n > 1 {
        factors.push(n);
    }

    factors
}

fn d(n: u128) -> u128 {
    if n < 2 {
        return 0;
    }

    let factors: Vec<u64> = if n < 10_000_000_000_000_000_000u128 { // < 10^19
        prime_factors(n as u64)
    } else {
        let g = (n / 100) as u64;
        let mut f = prime_factors(g);
        f.extend([2, 2, 5, 5]);
        f
    };

    let len = factors.len();
    if len == 1 {
        return 1;
    }
    if len == 2 {
        return factors[0] as u128 + factors[1] as u128;
    }

    let first = factors[0] as u128;
    let quotient = n / first;
    d(quotient) * first + quotient
}

fn main() {
    let mut ad = vec![0i64; 200];

    for n in -99i32..=100i32 {
        let abs_n = if n < 0 { (-n) as u128 } else { n as u128 };
        let d_pos = d(abs_n);

        // Safe cast: for |n| <= 100, D(n) is small (< 300), fits in i64 easily
        let d_pos_i64 = d_pos as i64;

        let val = if n < 0 { -d_pos_i64 } else { d_pos_i64 };
        ad[(n + 99) as usize] = val;
    }

    for (i, &val) in ad.iter().enumerate() {
        print!("{:4}", val);
        if (i + 1) % 10 == 0 {
            println!();
        } else {
            print!(" ");
        }
    }
    println!();

    let mut pow: u128 = 1;
    for m in 1..=20 {
        pow *= 10;
        let result = d(pow) / 7;
        println!("D(10^{m:2}) / 7 = {result}");
    }
}
