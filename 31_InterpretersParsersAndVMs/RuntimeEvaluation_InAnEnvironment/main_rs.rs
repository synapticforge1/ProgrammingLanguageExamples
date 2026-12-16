// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
use std::collections::HashMap;

struct Parser<'a> {
    s: &'a [u8],
    pos: usize,
    env: &'a HashMap<String, i64>,
}

impl<'a> Parser<'a> {
    fn skip(&mut self) {
        while self.pos < self.s.len() && self.s[self.pos] == b' ' {
            self.pos += 1;
        }
    }

    fn parse_atom(&mut self) -> i64 {
        self.skip();
        if self.pos < self.s.len() && self.s[self.pos].is_ascii_digit() {
            let mut v = 0i64;
            while self.pos < self.s.len() && self.s[self.pos].is_ascii_digit() {
                v = v * 10 + (self.s[self.pos] - b'0') as i64;
                self.pos += 1;
            }
            return v;
        }
        if self.pos < self.s.len() && (self.s[self.pos].is_ascii_alphabetic() || self.s[self.pos] == b'_') {
            let start = self.pos;
            while self.pos < self.s.len() && (self.s[self.pos].is_ascii_alphanumeric() || self.s[self.pos] == b'_') {
                self.pos += 1;
            }
            let name = std::str::from_utf8(&self.s[start..self.pos]).unwrap();
            return *self.env.get(name).expect("unbound name");
        }
        if self.pos < self.s.len() && self.s[self.pos] == b'(' {
            self.pos += 1;
            let v = self.parse_power();
            self.skip();
            assert!(self.pos < self.s.len() && self.s[self.pos] == b')', "expected )");
            self.pos += 1;
            return v;
        }
        panic!("syntax error");
    }

    // power := atom [ "**" power ]   (right associative)
    fn parse_power(&mut self) -> i64 {
        let base = self.parse_atom();
        self.skip();
        if self.s[self.pos..].starts_with(b"**") {
            self.pos += 2;
            let e = self.parse_power();
            let mut r = 1i64;
            for _ in 0..e {
                r *= base;
            }
            return r;
        }
        base
    }
}

fn eval_in(code: &str, env: &HashMap<String, i64>) -> i64 {
    let mut p = Parser { s: code.as_bytes(), pos: 0, env };
    let v = p.parse_power();
    p.skip();
    assert!(p.pos == p.s.len(), "trailing input");
    v
}

fn eval_with_x(code: &str, a: i64, b: i64) -> i64 {
    let env_a = HashMap::from([("x".to_string(), a)]);
    let env_b = HashMap::from([("x".to_string(), b)]);
    eval_in(code, &env_b) - eval_in(code, &env_a)
}

fn main() {
    println!("{}", eval_with_x("2 ** x", 3, 5));
}
