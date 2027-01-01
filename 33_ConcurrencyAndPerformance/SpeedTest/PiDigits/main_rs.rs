---
[dependencies]
---
// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
use std::ffi::{CStr, c_char, c_int, c_ulong, c_void};
use std::mem::MaybeUninit;
use std::time::Instant;

const BILLION: u64 = 1_000_000_000;

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
fn one_digit_at_a_time(n: usize) -> String {
    let passes = n + 10;
    let mut rest = vec![2u32; passes * 10 / 3 + 10];
    let mut digits: Vec<u8> = Vec::with_capacity(passes);
    for _ in 0..passes {
        let mut carry = 0;
        for (i, rest) in rest.iter_mut().enumerate().skip(1).rev() {
            let i = i as u32;
            let number = *rest * 10 + carry;
            *rest = number % (2 * i + 1);
            carry = number / (2 * i + 1) * i;
        }
        let number = rest[0] * 10 + carry;
        let mut digit = number / 10;
        rest[0] = number % 10;
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if digit == 10 {
            digit = 0;
            for before in digits.iter_mut().rev() {
                if *before < b'9' {
                    *before += 1;
                    break;
                }
                *before = b'0';
            }
        }
        digits.push(b'0' + digit as u8);
    }
    digits.truncate(n);
    String::from_utf8(digits).unwrap()
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
fn nine_digits_at_a_time(n: usize) -> String {
    let passes = (n + 7) / 9 + 1;
    let mut rest = vec![2u32; passes * 30 + 10];
    let mut groups: Vec<u64> = Vec::with_capacity(passes);
    for done in 0..passes {
        let mut carry = 0;
        let places = (passes - done) * 30 + 10;
        for (i, rest) in rest[..places].iter_mut().enumerate().skip(1).rev() {
            let i = i as u64;
            let number = *rest as u64 * BILLION + carry;
            let whole = number / (2 * i + 1);
            *rest = (number - whole * (2 * i + 1)) as u32;
            carry = whole * i;
        }
        if done == 0 {
            carry += 2 * BILLION; // the first group is 3141592653
        } else if carry >= BILLION {
            carry -= BILLION;
            for before in groups.iter_mut().rev() {
                if *before < BILLION - 1 {
                    *before += 1;
                    break;
                }
                *before = 0;
            }
        }
        groups.push(carry);
    }
    let mut digits: String = groups.iter().map(|group| format!("{group:09}")).collect();
    digits.truncate(n);
    digits
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
#[repr(C)]
struct Mpz {
    allocated: c_int,
    size: c_int,
    limbs: *mut c_void,
}

#[link(name = "gmp")]
unsafe extern "C" {
    #[link_name = "__gmpz_init"]
    fn mpz_init(x: *mut Mpz);
    #[link_name = "__gmpz_clear"]
    fn mpz_clear(x: *mut Mpz);
    #[link_name = "__gmpz_import"]
    fn mpz_import(x: *mut Mpz, count: usize, order: c_int, size: usize, endian: c_int, nails: usize, from: *const u64);
    #[link_name = "__gmpz_mul"]
    fn mpz_mul(x: *mut Mpz, a: *const Mpz, b: *const Mpz);
    #[link_name = "__gmpz_addmul"]
    fn mpz_addmul(x: *mut Mpz, a: *const Mpz, b: *const Mpz);
    #[link_name = "__gmpz_submul"]
    fn mpz_submul(x: *mut Mpz, a: *const Mpz, b: *const Mpz);
    #[link_name = "__gmpz_ui_pow_ui"]
    fn mpz_ui_pow_ui(x: *mut Mpz, base: c_ulong, exponent: c_ulong);
    #[link_name = "__gmpz_sqrt"]
    fn mpz_sqrt(x: *mut Mpz, a: *const Mpz);
    #[link_name = "__gmpz_tdiv_q"]
    fn mpz_tdiv_q(x: *mut Mpz, a: *const Mpz, b: *const Mpz);
    #[link_name = "__gmpz_get_str"]
    fn mpz_get_str(text: *mut c_char, base: c_int, x: *const Mpz) -> *mut c_char;
}

// An mpz_t that frees its memory at the end of its life. Every method changes the number in place, so no new one is made.
struct Big(Mpz);

impl Big {
    fn new(value: u64) -> Self {
        let mut number = MaybeUninit::uninit();
        let mut number = unsafe {
            mpz_init(number.as_mut_ptr());
            Big(number.assume_init())
        };
        number.set(value);
        number
    }
    // mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
    fn set(&mut self, value: u64) {
        unsafe { mpz_import(&mut self.0, 1, -1, 8, 0, 0, &value) }
    }
    fn multiply(&mut self, by: &Big) {
        unsafe { mpz_mul(&mut self.0, &self.0, &by.0) }
    }
    fn add_product(&mut self, a: &Big, b: &Big) {
        unsafe { mpz_addmul(&mut self.0, &a.0, &b.0) }
    }
    fn subtract_product(&mut self, a: &Big, b: &Big) {
        unsafe { mpz_submul(&mut self.0, &a.0, &b.0) }
    }
    fn digits(&self, n: usize) -> String {
        let mut text = vec![0u8; n + 2];
        unsafe {
            mpz_get_str(text.as_mut_ptr().cast(), 10, &self.0);
            CStr::from_ptr(text.as_ptr().cast()).to_str().unwrap().to_owned()
        }
    }
}

impl Drop for Big {
    fn drop(&mut self) {
        unsafe { mpz_clear(&mut self.0) }
    }
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
fn add_terms(a: u64, b: u64) -> (Big, Big, Big) {
    if b - a <= 32 {
        let (mut p, mut q, mut t, mut factor) = (Big::new(1), Big::new(1), Big::new(0), Big::new(0));
        for k in a..b {
            if k > 0 {
                factor.set((6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                p.multiply(&factor);
                for value in [k * k * k, 10939058860032000] {
                    factor.set(value);
                    q.multiply(&factor);
                    t.multiply(&factor);
                }
            }
            factor.set(545140134 * k + 13591409);
            if k % 2 == 1 { t.subtract_product(&p, &factor) } else { t.add_product(&p, &factor) }
        }
        return (p, q, t);
    }
    let middle = (a + b) / 2;
    let (mut p, mut q, mut t) = add_terms(a, middle);
    let (p2, q2, t2) = add_terms(middle, b);
    t.multiply(&q2);
    t.add_product(&p, &t2);
    p.multiply(&p2);
    q.multiply(&q2);
    (p, q, t)
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
fn all_at_once(n: usize) -> String {
    let (_, mut q, mut t) = add_terms(0, n as u64 / 14 + 2);
    let mut root = Big::new(0);
    unsafe { mpz_ui_pow_ui(&mut root.0, 10, 2 * n as c_ulong + 10) };
    root.multiply(&Big::new(10005));
    unsafe { mpz_sqrt(&mut root.0, &root.0) }; // has 6 digits more than needed
    q.multiply(&root);
    q.multiply(&Big::new(426880));
    t.multiply(&Big::new(1_000_000));
    unsafe { mpz_tdiv_q(&mut q.0, &q.0, &t.0) };
    q.digits(n)
}

fn report(name: &str, n: usize, pi_digits: fn(usize) -> String) {
    let start = Instant::now();
    let digits = pi_digits(n);
    let ms = start.elapsed().as_secs_f64() * 1000.0;
    let sum: u32 = digits.bytes().map(|digit| (digit - b'0') as u32).sum();
    println!("{name}, {n} digits: ends in {}, sum of the digits = {sum}", &digits[n - 10..]);
    eprintln!("{name}, {n} digits: {ms:.3} ms");
}

fn main() {
    report("One digit at a time", 1000, one_digit_at_a_time);
    report("Nine digits at a time", 1000, nine_digits_at_a_time);
    report("All at once", 1000, all_at_once);
    report("All at once", 10000, all_at_once);
}
