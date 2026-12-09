use std::cmp::Ordering;

const LIMIT: usize = 1000;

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

fn compare(a: &i32, b: &i32) -> Ordering {
    a.cmp(b)
}

fn eligible_divisors(n: u32) -> Vec<u32> {
    if n < 1 {
        return Vec::new();
    }
    let mut divs = Vec::new();
    let mut k = 1;
    if n % 2 != 0 {
        k = 2;
    }
    for i in ((k + 1)..).take_while(|&i| i * i <= n).step_by(k as usize) {
        if n % i == 0 {
            divs.push(i);
            let j = n / i;
            if j != i {
                divs.push(j);
            }
        }
    }
    if divs.len() > 1 {
        divs.sort_unstable_by(compare);
    }
    divs
}

fn main() {
    println!("Calmo numbers under 1,000:");
    println!("Number  Eligible divisors           Partial sums");
    println!("------------------------------------------------");

    for i in 2..LIMIT as u32 {
        let mut ed = eligible_divisors(i);
        if ed.is_empty() || ed.len() % 3 != 0 {
            continue;
        }
        let mut is_calmo = true;
        let mut ps = Vec::new();

        for chunk in ed.chunks_exact(3) {
            let sum: u32 = chunk.iter().sum();
            if !is_prime(sum) {
                is_calmo = false;
                break;
            }
            ps.push(sum);
        }

        if is_calmo {
            print!("{:3}     [", i);
            for (j, &div) in ed.iter().enumerate() {
                if j != ed.len() - 1 {
                    print!("{}, ", div);
                } else {
                    print!("{}", div);
                }
            }
            print!("]  \t[");
            for (j, &sum) in ps.iter().enumerate() {
                if j != ps.len() - 1 {
                    print!("{}, ", sum);
                } else {
                    print!("{}", sum);
                }
            }
            println!("]");
        }
    }
}