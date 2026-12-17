// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for current Rust (impl Fn needs no feature gate). See ATTRIBUTION.md.
fn compose<'a, F, G, T, U, V>(f: F, g: G) -> impl Fn(T) -> V + 'a
where
    F: Fn(U) -> V + 'a,
    G: Fn(T) -> U + 'a,
{
    move |x| f(g(x))
}

fn main() {
    let fs: Vec<Box<dyn Fn(f64) -> f64>> = vec![
        Box::new(compose(f64::sin, f64::asin)),
        Box::new(compose(f64::cos, f64::acos)),
        Box::new(compose(|x: f64| x.powf(3.0), |x: f64| x.powf(1.0 / 3.0))),
    ];
    // each value rounded to 14 significant digits (D74)
    let r: Vec<String> = fs.iter().map(|f| format!("{:?}", format!("{:.13e}", f(0.5)).parse::<f64>().unwrap())).collect();
    println!("[{}]", r.join(", "));
}
