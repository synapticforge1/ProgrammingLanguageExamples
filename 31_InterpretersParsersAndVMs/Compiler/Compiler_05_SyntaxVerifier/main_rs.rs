// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (the Rosetta Code Rust solution checks with regular expressions and prints a different result format, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; Result replaces C's longjmp.
use std::env;
use std::fs;

struct Parser<'a> {
    src: &'a [u8], // the statement being checked
    pos: usize,    // current position in it
}

type Res = Result<(), ()>;

impl<'a> Parser<'a> {
    fn ch(&self, i: usize) -> u8 {
        if i < self.src.len() { self.src[i] } else { 0 }
    }

    fn at(&mut self, c: u8) -> bool {
        if self.ch(self.pos) == c {
            self.pos += 1;
            true
        } else {
            false
        }
    }

    fn test(&self, s: &str) -> bool {
        let n = s.len();
        self.src[self.pos..].starts_with(s.as_bytes())
            && !self.ch(self.pos + n).is_ascii_alphanumeric()
            && self.ch(self.pos + n) != b'_'
    }

    fn is(&mut self, s: &str) -> bool {
        if self.test(s) {
            self.pos += s.len();
            true
        } else {
            false
        }
    }

    fn error(&self, message: &str) -> Res {
        println!(
            "false  {}\n{}^ {}",
            String::from_utf8_lossy(self.src),
            " ".repeat(self.pos + 7),
            message
        );
        Err(())
    }

    fn skip_space(&mut self) {
        while matches!(self.ch(self.pos), b' ' | 9..=13) {
            self.pos += 1;
        }
    }

    fn expr(&mut self, level: u32) -> Res {
        self.skip_space();
        if self.at(b'(') {
            self.expr(0)?;
            if !self.at(b')') {
                return self.error("missing close paren");
            }
        } else if level <= 4 && self.is("not") {
            self.expr(6)?;
        } else if self.test("or") || self.test("and") || self.test("not") {
            return self.error("expected a primary, found an operator");
        } else if self.ch(self.pos).is_ascii_digit() {
            while self.ch(self.pos).is_ascii_digit() {
                self.pos += 1;
            }
        } else if self.ch(self.pos).is_ascii_alphabetic() {
            while self.ch(self.pos).is_ascii_alphanumeric() || self.ch(self.pos) == b'_' {
                self.pos += 1;
            }
        } else {
            return self.error("expected a primary");
        }

        loop {
            // then look for zero or more valid following operators
            self.skip_space();
            if level <= 2 && self.is("or") {
                self.expr(3)?;
            } else if level <= 3 && self.is("and") {
                self.expr(4)?;
            } else if level <= 4 && (self.at(b'=') || self.at(b'<')) {
                self.expr(5)?;
            } else if level == 5 && (self.ch(self.pos) == b'=' || self.ch(self.pos) == b'<') {
                return self.error("non-associative");
            } else if level <= 6 && (self.at(b'+') || self.at(b'-')) {
                self.expr(7)?;
            } else if level <= 7 && (self.at(b'*') || self.at(b'/')) {
                self.expr(8)?;
            } else {
                break;
            }
        }
        Ok(())
    }
}

fn parse(source: &str) {
    let mut p = Parser { src: source.as_bytes(), pos: 0 };
    if p.expr(0).is_err() {
        return;
    }
    if p.pos < p.src.len() {
        let _ = p.error("unexpected character following valid parse");
        return;
    }
    println!(" true  {}", source);
}

fn main() {
    let path = env::args().nth(1).unwrap_or_else(|| "rsc/input.txt".to_string());
    let text = fs::read_to_string(path).expect("cannot read the input file");
    for line in text.split('\n') {
        let line = line.trim_end_matches('\r');
        if !line.is_empty() {
            parse(line);
        }
    }
}
