// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn partial<'a>(
    f: impl Fn(&dyn Fn(i64) -> i64, &[i64]) -> Vec<i64> + 'a,
    g: impl Fn(i64) -> i64 + 'a,
) -> impl Fn(&[i64]) -> Vec<i64> + 'a {
    move |x| f(&g, x)
}

fn fs(f: &dyn Fn(i64) -> i64, x: &[i64]) -> Vec<i64> {
    x.iter().map(|&a| f(a)).collect()
}

fn f1(a: i64) -> i64 {
    a * 2
}

fn f2(a: i64) -> i64 {
    a * a
}

fn show(v: &[i64]) -> String {
    let parts: Vec<String> = v.iter().map(|n| n.to_string()).collect();
    format!("[{}]", parts.join(", "))
}

fn main() {
    let fsf1 = partial(fs, f1);
    let fsf2 = partial(fs, f2);

    println!("{}", show(&fsf1(&[1, 2, 3, 4])));
    println!("{}", show(&fsf2(&[1, 2, 3, 4])));
}
