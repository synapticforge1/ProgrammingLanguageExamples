use std::time::{Instant};

fn runner() {
    for i in 1..=100000 {
      print!("{} ",i);}
    println!("");}

fn main(){
  let st = Instant::now();
  runner();
  println!("{:?} ms",st.elapsed().as_millis());}
