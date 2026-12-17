---
[dependencies]
evalexpr = "11.3.0"
itertools = "0.12.0"
---
// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D75): evalexpr has no `^`, `|` or `&` on booleans, so the text is passed to it with `^` as `!=`, `|` as `||` and `&` as `&&`, and results print as 1 and 0 (was True and False) like the Python version.
use evalexpr::*;
use itertools::Itertools;
use std::collections::HashSet;
use std::io::{self, Write};

fn main() {
    loop {
        print!("\nBoolean expression: ");
        io::stdout().flush().unwrap();

        let mut bexp = String::new();
        // read_line gives 0 bytes at the end of input, which ends the loop like an empty line
        io::stdin().read_line(&mut bexp).unwrap();
        let bexp = bexp.trim();

        if bexp.is_empty() {
            println!("\nThank you");
            break;
        }

        // Variable extraction with the fix for E0277
        let names: Vec<String> = bexp
            .split(|c: char| !c.is_alphanumeric() && c != '_')
            .filter(|s| !s.is_empty() && s.chars().next().unwrap().is_alphabetic())
            .filter(|&s| {
                let lower = s.to_lowercase();
                lower != "true" && lower != "false"
            })
            .map(|s| s.to_string()) // Crucial: Convert &str to String
            .collect::<HashSet<_>>()
            .into_iter()
            .sorted()
            .collect();

        println!("\n{} : {}", names.join(" "), bexp);

        let repeat_count = names.len();
        
        // Handle expressions with no variables (like 12==12)
        if names.is_empty() {
            evaluate_and_print(bexp, &names, &vec![]);
        } else {
            let combinations = (0..repeat_count)
                .map(|_| vec![0, 1])
                .multi_cartesian_product();

            for values in combinations {
                evaluate_and_print(bexp, &names, &values);
            }
        }
    }
}

fn evaluate_and_print(bexp: &str, names: &[String], values: &[i32]) {
    let mut context = HashMapContext::new();
    for (name, &val) in names.iter().zip(values.iter()) {
        context.set_value(name.clone(), Value::from(val != 0)).unwrap();
    }

    // evalexpr's boolean operators: xor is `!=`, or is `||`, and is `&&`
    let text = bexp.replace('^', "!=").replace('|', "||").replace('&', "&&");
    match eval_boolean_with_context(&text, &context) {
        Ok(res) => {
            let val_str = values.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" ");
            // Outputs 1 or 0 to match Python's integer results
            let bool_str = if res { "1" } else { "0" };
            println!("{} : {}", val_str, bool_str);
        }
        Err(e) => println!("Error: {}", e),
    }
}