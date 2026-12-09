use std::collections::HashMap;

fn prime_factors(mut n: u64) -> Vec<u64> {
    if n < 2 {
        return vec![];
    }
    let mut factors = Vec::new();
    let inc = [4, 2, 4, 2, 4, 6, 2, 6];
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
    let mut k = 7;
    let mut i = 0;
    while k * k <= n {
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

fn d(mut n: f64) -> f64 {
    if n < 0.0 {
        return -d(-n);
    }
    if n < 2.0 {
        return 0.0;
    }
    let factors = if n < 1e19 {
        prime_factors(n as u64)
    } else {
        let mut factors = prime_factors((n / 100.0) as u64);
        factors.extend_from_slice(&[2, 2, 5, 5]);
        factors
    };
    match factors.len() {
        0 => 0.0,
        1 => 1.0,
        2 => factors[0] as f64 + factors[1] as f64,
        _ => {
            n /= factors[0] as f64;
            d(n) * factors[0] as f64 + n
        }
    }
}

fn main() {
    let mut ad: HashMap<i32, u64> = HashMap::new();
    for n in -99..=100 {
        ad.insert(n, d(n as f64) as u64);
    }
    for (i, n) in ad.iter().enumerate() {
        print!("{:4} ", n.to_string());
        if (i + 1) % 10 == 0 {
            println!();
        }
    }
    println!();
    let mut pow = 1.0;
    for m in 1..=20 {
        pow *= 10.0;
        println!("D(10^{:2}) / 7 = {:.0}", m, d(pow) / 7.0);
    }
}


