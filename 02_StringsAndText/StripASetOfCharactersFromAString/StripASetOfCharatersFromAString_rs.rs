fn strip_characters(original : &str, to_strip : &str) -> String {
    let mut result = String::new();
    for c in original.chars() {
        if !to_strip.contains(c) {
           result.push(c);
       }
    }
    result
}

fn main() {
    println!("{}", strip_characters("She was a soul stripper. She took my heart!", "aei"));
}