---
[dependencies]
num-bigint = "0.4"
num-traits = "0.2"
---
// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use num_bigint::BigInt;
use num_traits::ToPrimitive;

struct PiGenerator {
    q: BigInt,
    r: BigInt,
    t: BigInt,
    k: BigInt,
    n: BigInt,
    l: BigInt,
}

impl PiGenerator {
    fn new() -> Self {
        Self {
            q: BigInt::from(1),
            r: BigInt::from(0),
            t: BigInt::from(1),
            k: BigInt::from(1),
            n: BigInt::from(3),
            l: BigInt::from(3),
        }
    }

    fn next(&mut self) -> i32 {
        loop {
            // Equivalent to: 4n * q + r - t < n * t
            if (&self.q * 4u32 + &self.r - &self.t) < (&self.n * &self.t) {
                let result = self.n.to_i32().unwrap();
                
                // nr = 10n * (r - n * t)
                let nr = BigInt::from(10) * (&self.r - &self.n * &self.t);
                
                // n = (10n * (3n * q + r)) / t - 10n * n
                self.n = (BigInt::from(10) * (BigInt::from(3) * &self.q + &self.r)) / &self.t 
                         - (BigInt::from(10) * &self.n);
                
                self.q *= 10;
                self.r = nr;
                
                return result;
            } else {
                // nr = (2n * q + r) * l
                let nr = (BigInt::from(2) * &self.q + &self.r) * &self.l;
                
                // nn = (q * (7n * k) + 2n + (r * l)) / (t * l)
                let nn = (&self.q * (BigInt::from(7) * &self.k) + BigInt::from(2) + (&self.r * &self.l)) 
                         / (&self.t * &self.l);
                
                self.q *= &self.k;
                self.t *= &self.l;
                self.l += 2;
                self.k += 1;
                self.n = nn;
                self.r = nr;
            }
        }
    }
}

fn main() {
    let mut pi_generator = PiGenerator::new();
    let mut line = String::new();
    
    for count in 0..1000 {
        line.push_str(&pi_generator.next().to_string());
        
        if (count + 1) % 40 == 0 {
            println!("{}", line);
            line.clear();
        }
    }
    
    if !line.is_empty() {
        println!("{}", line);
    }
}