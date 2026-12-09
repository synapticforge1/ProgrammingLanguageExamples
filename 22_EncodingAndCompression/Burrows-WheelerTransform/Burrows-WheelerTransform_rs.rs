use std::cmp::Ordering;

const STX: char = '\u{0002}';
const ETX: char = '\u{0003}';

fn compare_strings(a: &String, b: &String) -> Ordering {
    a.cmp(b)
}

fn bwt(s: &str) -> Result<String, &'static str> {
    if s.contains(STX) || s.contains(ETX) {
        return Err("String can't contain STX or ETX");
    }
    let len = s.len() + 2;
    let ss = format!("{}{}{}", STX, s, ETX);
    let mut table: Vec<String> = Vec::new();
    for i in 0..len {
        let str = format!("{}{}", &ss[i..], &ss[..i]);
        table.push(str);
    }
    table.sort_by(compare_strings);
    let result: String = table.iter().map(|s| s.chars().last().unwrap()).collect();
    Ok(result)
}

fn ibwt(r: &str) -> String {
    let len = r.len();
    let mut table: Vec<String> = vec![String::new(); len];
    for _ in 0..len {
        for j in 0..len {
            table[j].insert(0, r.chars().nth(j).unwrap());
        }
        table.sort_by(compare_strings);
    }
    table.into_iter().find(|s| s.ends_with(ETX)).unwrap()[1..len - 1].to_string()
}

fn make_printable(s: &str) -> String {
    s.chars().map(|c| match c {
        STX => '^',
        ETX => '|',
        _ => c,
    }).collect()
}

fn main() {
    let tests = [
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\u{0002}ABC\u{0003}",
    ];
    for test in tests.iter() {
        let t = make_printable(test);
        println!("{}", t);
        println!(" --> ");
        match bwt(test) {
            Ok(r) => {
                let t = make_printable(&r);
                println!("{}", t);
                let s = ibwt(&r);
                let t = make_printable(&s);
                println!(" --> {}\n", t);
            }
            Err(e) => {
                println!("ERROR: {}\n", e);
            }
        }
    }
}


