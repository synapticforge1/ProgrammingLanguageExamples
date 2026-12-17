// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no Rust solution; the task is omitted for Rust). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no reflection (D73), so the program reads its own source file, main_rs.rs, finds the definition of
// some_func and prints its name, file, line and source text.
fn some_func() {
    println!("some_func called");
}

fn main() {
    let text = match std::fs::read_to_string("main_rs.rs") {
        Ok(t) => t,
        Err(_) => {
            println!("cannot read the source file");
            return;
        }
    };
    let mut found = false;
    for (i, line) in text.lines().enumerate() {
        if !found && line.starts_with("fn some_func(") {
            found = true;
            println!("Name of function : some_func\nName of file     : main_rs.rs\nLine number      : {}\nSource           :", i + 1);
        }
        if found {
            println!("{}", line);
            if line.starts_with('}') {
                break;
            }
        }
    }
}
