---
[dependencies]
regex = "1.10"
lazy_static = "1.4"
---
// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use regex::{Regex, Captures};
use lazy_static::lazy_static;

lazy_static! {
    static ref R2: Regex = Regex::new(r"[ ]{2,}").unwrap();
    static ref R3: Regex = Regex::new(r"\s").unwrap();
    static ref R5: Regex = Regex::new(r"\d+").unwrap();
}

const UC_ACCENTED: &[&str] = &["ÀÁÂÃÄÅ", "Ç", "ÈÉÊË", "ÌÍÎÏ", "Ñ", "ÒÓÔÕÖØ", "ÙÚÛÜ", "ÝŸ"];
const LC_ACCENTED: &[&str] = &["àáâãäå", "ç", "èéêë", "ìíîï", "ñ", "òóôõöø", "ùúûü", "ýÿ"];
const UC_NORMAL: &str = "ACEINOUY";
const LC_NORMAL: &str = "aceinouy";

// --- Selectors ---

fn selector1(s: &str) -> String { s.trim_start_matches(' ').to_string() }

fn selector2(s: &str) -> String { R2.replace_all(s, " ").into_owned() }

fn selector3(s: &str) -> String { R3.replace_all(s, " ").into_owned() }

fn selector4(s: &str) -> String { s.to_lowercase() }

fn selector5(s: &str) -> String {
    R5.replace_all(s, |caps: &Captures| {
        format!("{:0>20}", &caps[0])
    }).into_owned()
}

fn selector6(s: &str) -> String {
    let lower = s.to_lowercase();
    if lower.starts_with("the ") { return s[4..].to_string(); }
    if lower.starts_with("an ") { return s[3..].to_string(); }
    if lower.starts_with("a ") { return s[2..].to_string(); }
    s.to_string()
}

fn selector7(s: &str) -> String {
    let mut result = String::new();
    for c in s.chars() {
        let mut found = false;
        for (i, &ucs) in UC_ACCENTED.iter().enumerate() {
            if ucs.contains(c) {
                result.push(UC_NORMAL.chars().nth(i).unwrap());
                found = true; break;
            }
        }
        if !found {
            for (i, &lcs) in LC_ACCENTED.iter().enumerate() {
                if lcs.contains(c) {
                    result.push(LC_NORMAL.chars().nth(i).unwrap());
                    found = true; break;
                }
            }
        }
        if !found { result.push(c); }
    }
    result.to_lowercase()
}

fn selector8(s: &str) -> String {
    let mut res = s.to_string();
    let uc_ligs = ["Æ", "Ĳ", "Œ"];
    let uc_seps = ["AE", "IJ", "OE"];
    let lc_ligs = ["æ", "ĳ", "œ"];
    let lc_seps = ["ae", "ij", "oe"];
    
    for (i, lig) in uc_ligs.iter().enumerate() { res = res.replace(lig, uc_seps[i]); }
    for (i, lig) in lc_ligs.iter().enumerate() { res = res.replace(lig, lc_seps[i]); }
    res
}

fn selector9(s: &str) -> String {
    let mut res = s.to_string();
    let misc = ["ß", "ſ", "ʒ"];
    let repl = ["ss", "s", "s"];
    for (i, m) in misc.iter().enumerate() { res = res.replace(m, repl[i]); }
    res
}

// Helper to mimic Python's display of whitespace
fn to_display_string(s: &str) -> String {
    s.replace('\t', "\\t")
     .replace('\n', "\\n")
     .replace('\r', "\\r")
     .replace('\x0B', "\\u000b")
     .replace('\x0C', "\\u000c")
}

fn main() {
    println!("The 9 string lists, sorted 'naturally':\n");

    let mut s1 = vec!["ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"];
    s1.sort_by_key(|s| selector1(s));
    for s in s1 { println!("'{}'", s); }

    let mut s2 = vec!["ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"];
    println!();
    s2.sort_by_key(|s| selector2(s));
    for s in s2 { println!("'{}'", s); }

    let mut s3 = vec!["Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\x0Cspaces: 3-1", "Equiv.\x0Bspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"];
    println!();
    s3.sort_by_key(|s| selector3(s));
    for s in s3 { println!("'{}'", to_display_string(s)); }

    let mut s4 = vec!["cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"];
    println!();
    s4.sort_by_key(|s| selector4(s));
    for s in s4 { println!("'{}'", s); }

    let mut s5 = vec!["foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"];
    println!();
    s5.sort_by_key(|s| selector5(s));
    for s in s5 { println!("'{}'", s); }

    let mut s6 = vec!["The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda"];
    println!();
    s6.sort_by_key(|s| selector6(s));
    for s in s6 { println!("'{}'", s); }

    let mut s7 = vec!["Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"];
    println!();
    s7.sort_by_key(|s| selector7(s));
    for s in s7 { println!("'{}'", s); }

    let mut s8 = vec!["Ĳ ligatured ij", "no ligature"];
    println!();
    s8.sort_by_key(|s| selector8(s));
    for s in s8 { println!("'{}'", s); }

    let mut s9 = vec!["Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1"];
    println!();
    s9.sort_by_key(|s| selector9(s));
    for s in s9 { println!("'{}'", s); }
}