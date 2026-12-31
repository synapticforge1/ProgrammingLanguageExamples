// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
use std::collections::HashMap;
use std::fs;
use std::process;

const MAX_INCLUDE_DEPTH: i32 = 5;

#[derive(Default)]
struct State {
    constants: HashMap<String, String>,
    macros: HashMap<String, (Vec<String>, String)>,
    out: String,
}

fn is_word(c: u8) -> bool {
    c.is_ascii_alphanumeric() || c == b'_'
}
fn is_ident_start(c: u8) -> bool {
    c.is_ascii_alphabetic() || c == b'_'
}
fn is_param_char(c: u8) -> bool {
    is_word(c) || c == b'.' || c == b',' || c == b' ' || c == b'\t'
}

fn fail(message: &str) -> ! {
    eprintln!("{}", message);
    process::exit(1);
}

// #include "file" -> file name
fn match_include(line: &str) -> Option<&str> {
    let b = line.as_bytes();
    if !line.starts_with("#include") {
        return None;
    }
    let mut i = 8;
    if i >= b.len() || (b[i] != b' ' && b[i] != b'\t') {
        return None;
    }
    while i < b.len() && (b[i] == b' ' || b[i] == b'\t') {
        i += 1;
    }
    if i >= b.len() || b[i] != b'"' {
        return None;
    }
    i += 1;
    let start = i;
    if i >= b.len() || !is_ident_start(b[i]) {
        return None;
    }
    while i < b.len() && (is_word(b[i]) || b[i] == b'.' || b[i] == b'/') {
        i += 1;
    }
    if i >= b.len() || b[i] != b'"' {
        return None;
    }
    let name = &line[start..i];
    i += 1;
    while i < b.len() && (b[i] == b' ' || b[i] == b'\t') {
        i += 1;
    }
    if i == b.len() { Some(name) } else { None }
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> (name, params, expr)
fn match_define(line: &str) -> Option<(&str, Option<&str>, &str)> {
    let b = line.as_bytes();
    if !line.starts_with("#define") {
        return None;
    }
    let n = b.len();
    let mut i = 7;
    if i >= n || (b[i] != b' ' && b[i] != b'\t') {
        return None;
    }
    while i < n && (b[i] == b' ' || b[i] == b'\t') {
        i += 1;
    }
    if i >= n || !is_ident_start(b[i]) {
        return None;
    }
    let start = i;
    while i < n && is_word(b[i]) {
        i += 1;
    }
    let name = &line[start..i];
    let mut params = None;
    if i < n && b[i] == b'(' {
        i += 1;
        let pb = i;
        while i < n && is_param_char(b[i]) {
            i += 1;
        }
        if i >= n || b[i] != b')' {
            return None;
        }
        params = Some(&line[pb..i]);
        i += 1;
    }
    if i >= n || b[i] != b' ' {
        return None;
    }
    while i < n && b[i] == b' ' {
        i += 1;
    }
    Some((name, params, &line[i..]))
}

fn parse_parameters(params: &str) -> Vec<String> {
    params.split(',').map(|p| p.trim().to_string()).collect()
}

// Replaces whole words by f(word), or keeps the word when f gives None.
fn map_words(text: &str, f: &dyn Fn(&str) -> Option<String>) -> String {
    let b = text.as_bytes();
    let mut res = String::new();
    let mut i = 0;
    while i < b.len() {
        if is_word(b[i]) {
            let mut j = i;
            while j < b.len() && is_word(b[j]) {
                j += 1;
            }
            let w = &text[i..j];
            match f(w) {
                Some(r) => res.push_str(&r),
                None => res.push_str(w),
            }
            i = j;
        } else {
            res.push(b[i] as char);
            i += 1;
        }
    }
    res
}

fn expand_call(st: &State, name: &str, param_text: &str, original: &str) -> String {
    let args = parse_parameters(param_text);
    let (params, expr) = match st.macros.get(name) {
        Some((p, e)) if p.len() == args.len() => (p, e),
        _ => return original.to_string(),
    };
    let body = map_words(expr, &|w| params.iter().rposition(|p| p == w).map(|k| args[k].clone()));
    map_words(&body, &|w| st.constants.get(w).cloned())
}

fn expand_literal(st: &State, text: &str) -> String {
    let b = text.as_bytes();
    let n = b.len();
    let mut res = String::new();
    let mut i = 0;
    while i < n {
        if b[i] == b'#' {
            let mut j = i + 1;
            if j < n && is_ident_start(b[j]) {
                while j < n && is_word(b[j]) {
                    j += 1;
                }
                let name = &text[i + 1..j];
                if j < n && b[j] == b'(' {
                    j += 1;
                    let pb = j;
                    while j < n && is_param_char(b[j]) {
                        j += 1;
                    }
                    if j + 1 < n && b[j] == b')' && b[j + 1] == b'#' {
                        res.push_str(&expand_call(st, name, &text[pb..j], &text[i..j + 2]));
                        i = j + 2;
                        continue;
                    }
                }
            }
            res.push('#');
            i += 1;
        } else {
            let c = text[i..].chars().next().unwrap();
            res.push(c);
            i += c.len_utf8();
        }
    }
    res
}

fn preprocess(st: &mut State, source: &str, depth: i32) {
    let ends_with_newline = source.ends_with('\n');
    let mut lines: Vec<&str> = source.split('\n').collect();
    if lines.last() == Some(&"") {
        lines.pop();
    }
    let count = lines.len();
    for (n, line) in lines.into_iter().enumerate() {
        if let Some(inc) = match_include(line) {
            if depth + 1 > MAX_INCLUDE_DEPTH {
                fail("maximum include depth reached");
            }
            let text = fs::read_to_string(inc).unwrap_or_else(|e| fail(&e.to_string()));
            preprocess(st, &text, depth + 1);
            continue;
        }
        if let Some((name, params, expr)) = match_define(line) {
            match params {
                None => {
                    if st.constants.contains_key(name) {
                        fail(&format!("illegal constant redefinition '{}'", name));
                    }
                    st.constants.insert(name.to_string(), expr.to_string());
                }
                Some(p) => {
                    if st.macros.contains_key(name) {
                        fail(&format!("illegal macro redefinition '{}'", name));
                    }
                    st.macros.insert(name.to_string(), (parse_parameters(p), expr.to_string()));
                }
            }
            continue;
        }
        let expanded = expand_literal(st, line);
        st.out.push_str(&expanded);
        if n < count - 1 || ends_with_newline {
            st.out.push('\n');
        }
    }
}

fn main() {
    let infile = std::env::args().nth(1).unwrap_or_else(|| "rsc/input.txt".to_string());
    let text = fs::read_to_string(&infile).unwrap_or_else(|e| fail(&e.to_string()));
    let mut st = State::default();
    preprocess(&mut st, &text, 0);
    print!("{}", st.out);
}
