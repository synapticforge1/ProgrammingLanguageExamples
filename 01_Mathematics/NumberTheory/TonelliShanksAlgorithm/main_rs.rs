---
[dependencies]
num-bigint = "0.4"
num-traits = "0.2"
---
// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use num_bigint::BigInt;
use num_traits::{One, Zero}; // Removed unused ToPrimitive

struct TonelliShanks;

impl TonelliShanks {
    fn mod_pow(base: &BigInt, exp: &BigInt, p: &BigInt) -> BigInt {
        base.modpow(exp, p)
    }

    pub fn legendre(a: &BigInt, p: &BigInt) -> i32 {
        let exp = (p - 1) / 2;
        let res = Self::mod_pow(a, &exp, p);
        
        if res.is_one() {
            1
        } else if res == p - 1 {
            -1
        } else {
            0
        }
    }

    pub fn tonelli(n: &BigInt, p: &BigInt) -> BigInt {
        if Self::legendre(n, p) != 1 {
            panic!("not a square (mod p)");
        }

        let mut q = p - 1;
        let mut s = 0u32;
        while &q % 2 == BigInt::zero() {
            q /= 2;
            s += 1;
        }

        if s == 1 {
            return Self::mod_pow(n, &((p + 1) / 4), p);
        }

        let mut z = BigInt::from(2);
        while Self::legendre(&z, p) != -1 {
            z += 1;
        }

        let mut c = Self::mod_pow(&z, &q, p);
        let mut r = Self::mod_pow(n, &((&q + 1) / 2), p);
        let mut t = Self::mod_pow(n, &q, p);
        let mut m = s;

        while t != BigInt::one() {
            let mut t2 = t.clone();
            let mut i = 0u32;
            
            for j in 1..m {
                t2 = (&t2 * &t2) % p;
                if t2.is_one() {
                    i = j;
                    break;
                }
            }

            let exponent = BigInt::from(2).pow(m - i - 1);
            let b = Self::mod_pow(&c, &exponent, p);
            
            r = (&r * &b) % p;
            c = (&b * &b) % p;
            t = (&t * &c) % p;
            m = i;
        }

        r
    }
}

fn main() {
    let ttest: Vec<(&str, &str)> = vec![
        ("10", "13"),
        ("56", "101"),
        ("1030", "10009"),
        ("44402", "100049"),
        ("665820697", "1000000009"),
        ("881398088036", "1000000000039"),
        ("41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577"),
    ];

    for (n_str, p_str) in ttest {
        let n = n_str.parse::<BigInt>().unwrap();
        let p = p_str.parse::<BigInt>().unwrap();
        
        let r = TonelliShanks::tonelli(&n, &p);
        
        // FIX: Use &n so ownership isn't moved here
        assert_eq!((&r * &r) % &p, &n % &p);
        
        println!("n = {} p = {}", n, p);
        println!("\t  roots : {} {}", r, &p - &r);
    }
}
