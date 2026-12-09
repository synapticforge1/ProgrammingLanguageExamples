fn nth_root(n: f64, a: f64) -> f64 {

    let p = 1e-9_f64;
    let mut x0 = a / n;
 
    loop {
       let x1 = ((n-1.0)*x0+a/f64::powf(x0, n-1.0))/n;
       if (x1-x0).abs()<(x0*p).abs() { return x1 };
       x0 = x1
    }
 }
 
 fn main() {
    println!("{}", nth_root(3.0 , 8.0 ));
 }