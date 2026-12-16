// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Rust solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
struct Evaluator<'a> {
    s: &'a [u8],
    pos: usize,
    a: i32,
    b: i32,
}

impl<'a> Evaluator<'a> {
    fn peek(&mut self) -> u8 {
        while self.pos < self.s.len() && self.s[self.pos] == b' ' {
            self.pos += 1;
        }
        if self.pos < self.s.len() { self.s[self.pos] } else { 0 }
    }

    fn unary(&mut self) -> Result<i32, String> {
        let c = self.peek();
        if c == b'-' {
            self.pos += 1;
            return Ok(-self.unary()?);
        }
        if c.is_ascii_digit() {
            let mut n = 0;
            while self.pos < self.s.len() && self.s[self.pos].is_ascii_digit() {
                n = n * 10 + (self.s[self.pos] - b'0') as i32;
                self.pos += 1;
            }
            return Ok(n);
        }
        if c.is_ascii_lowercase() {
            let start = self.pos;
            while self.pos < self.s.len() && self.s[self.pos].is_ascii_lowercase() {
                self.pos += 1;
            }
            let name = std::str::from_utf8(&self.s[start..self.pos]).unwrap().to_string();
            return match name.as_str() {
                "abs" => {
                    if self.peek() != b'(' {
                        return Err("expected (".to_string());
                    }
                    self.pos += 1;
                    let v = self.expr()?;
                    if self.peek() != b')' {
                        return Err("expected )".to_string());
                    }
                    self.pos += 1;
                    Ok(v.abs())
                }
                "a" => Ok(self.a),
                "b" => Ok(self.b),
                _ => Err(format!("unknown name {}", name)),
            };
        }
        Err("unexpected character".to_string())
    }

    fn expr(&mut self) -> Result<i32, String> {
        let mut v = self.unary()?;
        while self.peek() == b'*' {
            self.pos += 1;
            v *= self.unary()?;
        }
        Ok(v)
    }
}

fn eval(src: &str, a: i32, b: i32) -> Result<i32, String> {
    let mut e = Evaluator { s: src.as_bytes(), pos: 0, a, b };
    let v = e.expr()?;
    if e.peek() != 0 {
        return Err("trailing input".to_string());
    }
    Ok(v)
}

fn main() {
    let a = -5;
    let b = 7;
    println!("{}", eval("abs(a * b)", a, b).unwrap());
}
