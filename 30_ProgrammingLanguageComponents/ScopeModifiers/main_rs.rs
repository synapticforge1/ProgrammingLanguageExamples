// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file held the delta_bearing template, a placeholder; replaced by this program.
static GLOBAL_X: &str = "From global scope";

fn outerfunc() {
    let x = "From scope at outerfunc";

    let scoped_local = || {
        let x = "scope local";
        format!("scoped_local scope gives x = {}", x)
    };
    println!("{}", scoped_local());

    let scoped_nonlocal = || format!("scoped_nonlocal scope gives x = {}", x);
    println!("{}", scoped_nonlocal());

    let scoped_global = || format!("scoped_global scope gives x = {}", GLOBAL_X);
    println!("{}", scoped_global());

    let scoped_notdefinedlocally = || format!("scoped_notdefinedlocally scope gives x = {}", x);
    println!("{}", scoped_notdefinedlocally());
}

fn main() {
    outerfunc();
}
