fn mom(w:f64, l:f64) -> f64 {
    return w*l*l/8.0;
}

fn main(){
    println!("{:?}",mom(100.0,10.0));
}