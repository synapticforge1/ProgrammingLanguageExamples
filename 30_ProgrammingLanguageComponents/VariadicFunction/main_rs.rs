// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the old file was the delta_bearing placeholder (D17); replaced. Rust has no variadic functions, so the macro takes the arguments and a slice function prints the runtime list.

macro_rules! print_all {
   ($($args:expr),*) => { $( println!("{}", $args); )* }
}

fn print_slice(things: &[&str]) {
    for x in things {
        println!("{}", x);
    }
}

fn main() {
   print_all!("Mary", "had", "a", "little", "lamb");
   let args = vec!["Rosetta", "Code", "Is", "Awesome!"];
   print_slice(&args);
}
