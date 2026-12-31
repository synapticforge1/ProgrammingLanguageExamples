---
[dependencies]
---
// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn is_prime(n: u32) -> bool {
    if n < 2 {
        return false;
    }
    if n % 2 == 0 {
        return n == 2;
    }
    if n % 3 == 0 {
        return n == 3;
    }
    let mut d = 5;
    while d * d <= n {
        if n % d == 0 {
            return false;
        }
        d += 2;
        if n % d == 0 {
            return false;
        }
        d += 4;
    }
    true
}

fn eligible_divisors(n: u32) -> Vec<u32> {
    if n < 1 {
        return vec![];
    }
    let mut divs = Vec::new();
    let start = if n % 2 == 0 { 1 } else { 2 };
    let mut i = start + 1;
    while i * i <= n {
        if n % i == 0 {
            divs.push(i);
            let j = n / i;
            if j != i {
                divs.push(j);
            }
        }
        i += 2;
    }
    if divs.len() > 1 {
        divs.sort_unstable();
    }
    divs
}

fn main() {
    println!("Calmo numbers under 1,000:");
    println!("Number  Eligible divisors           Partial sums");
    println!("------------------------------------------------");

    const LIMIT: u32 = 1000;
    for i in 2..LIMIT {
        let ed = eligible_divisors(i);
        if ed.is_empty() || ed.len() % 3 != 0 {
            continue;
        }

        let mut is_calmo = true;
        let mut ps = Vec::new();

        let mut j = 0;
        while j < ed.len() {
            let sum = ed[j] + ed[j + 1] + ed[j + 2];
            if !is_prime(sum) {
                is_calmo = false;
                break;
            }
            ps.push(sum);
            j += 3;
        }

        if is_calmo {
            let ed_string = ed.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(", ");
            let ps_string = ps.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(", ");
            println!("{:3}     [{}]  \t[{}]", i, ed_string, ps_string);
        }
    }
}
