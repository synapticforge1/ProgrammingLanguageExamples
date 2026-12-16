// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn prec(op: &str) -> Option<(i32, bool)> {
    match op {
        "^" => Some((4, true)),
        "*" | "/" => Some((3, false)),
        "+" | "-" => Some((2, false)),
        _ => None,
    }
}

fn parse_rpn(e: &str) -> String {
    const N_PREC: i32 = 9;
    let mut stack: Vec<(i32, String, String)> = Vec::new();
    println!("TOKEN  STACK");
    for tok in e.split_whitespace() {
        if let Some((p, r_assoc)) = prec(tok) {
            let rhs = stack.pop().unwrap();
            let lhs = stack.last_mut().unwrap();
            if lhs.0 < p || (lhs.0 == p && r_assoc) {
                lhs.1 = format!("({})", lhs.1);
            }
            lhs.2 = format!("Node({},'{}',{})", rhs.2, tok, lhs.2);
            lhs.1.push_str(&format!(" {} ", tok));
            if rhs.0 < p || (rhs.0 == p && !r_assoc) {
                lhs.1.push_str(&format!("({})", rhs.1));
            } else {
                lhs.1.push_str(&rhs.1);
            }
            lhs.0 = p;
        } else {
            stack.push((N_PREC, tok.to_string(), format!("'{}'", tok)));
        }
        let reps: Vec<&str> = stack.iter().map(|e| e.2.as_str()).collect();
        println!("{:<7}[{}]", tok, reps.join(", "));
    }
    stack[0].1.clone()
}

fn main() {
    let tests = ["3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"];
    for (i, t) in tests.iter().enumerate() {
        if i > 0 {
            println!();
        }
        let result = parse_rpn(t);
        println!("Input:  {}", t);
        println!("Output: {}", result);
    }
}
