// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
use std::{ops, fmt};

#[derive(Copy, Clone, Debug)]
enum Trit {
    True,
    Maybe,
    False,
}

impl ops::Not for Trit {
    type Output = Self;
    fn not(self) -> Self {
        match self {
            Trit::True => Trit::False,
            Trit::Maybe => Trit::Maybe,
            Trit::False => Trit::True,
        }
    }
}

impl ops::BitAnd for Trit {
    type Output = Self;
    fn bitand(self, other: Self) -> Self {
        match (self, other) {
            (Trit::True, Trit::True) => Trit::True,
            (Trit::False, _) | (_, Trit::False) => Trit::False,
            _ => Trit::Maybe,
        }
    }
}

impl ops::BitOr for Trit {
    type Output = Self;
    fn bitor(self, other: Self) -> Self {
        match (self, other) {
            (Trit::True, _) | (_, Trit::True) => Trit::True,
            (Trit::False, Trit::False) => Trit::False,
            _ => Trit::Maybe,
        }
    }
}

impl Trit {
    #[allow(dead_code)]
    fn imp(self, other: Self) -> Self {
        match self {
            Trit::True => other,
            Trit::Maybe => {
                if let Trit::True = other {
                    Trit::True
                } else {
                    Trit::Maybe
                }
            }
            Trit::False => Trit::True,
        }
    }

    fn eqv(self, other: Self) -> Self {
        match self {
            Trit::True => other,
            Trit::Maybe => Trit::Maybe,
            Trit::False => !other,
        }
    }

    // exclusive-or: the negation of equivalence
    fn xor(self, other: Self) -> Self {
        !self.eqv(other)
    }

    // the operand form pads TRUE to five columns, as the other languages print it
    fn pad(self) -> &'static str {
        match self {
            Trit::True => "TRUE ",
            Trit::Maybe => "MAYBE",
            Trit::False => "FALSE",
        }
    }
}

impl fmt::Display for Trit {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(
            f,
            "{}",
            match self {
                Trit::True => "TRUE",
                Trit::Maybe => "MAYBE",
                Trit::False => "FALSE",
            }
        )
    }
}

static TRITS: [Trit; 3] = [Trit::False, Trit::True, Trit::Maybe];

fn main() {
    println!();
    println!("Trit logical inverse, '~'");
    for &t in &TRITS {
        println!("  ~{} = {}", t.pad(), !t);
    }
    
    table("and", '&', |a, b| a & b);
    table("or", '|', |a, b| a | b);
    table("exclusive-or", '^', |a, b| a.xor(b));
}

fn table(title: &str, sym: char, f: impl Fn(Trit, Trit) -> Trit) {
    println!();
    println!("Trit logical {}, '{}'", title, sym);
    for &t1 in &TRITS {
        for &t2 in &TRITS {
            println!("  {} {} {} = {}", t1.pad(), sym, t2.pad(), f(t1, t2));
        }
    }
}
