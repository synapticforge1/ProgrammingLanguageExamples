---
[dependencies]
---
fn concatenate_arrays(x: &[i32], y: &[i32]) -> Vec<i32> {
    [x, y].concat()
}

fn main() {
    let a_vec: Vec<i32> = vec![1, 2, 3, 4, 5];
    let b_vec: Vec<i32> = vec![6; 5]; // creates a vector with 5 elements, all 6
    let c_vec = concatenate_arrays(&a_vec, &b_vec);
    println!("[{}] ~ [{}] => [{}]", 
        a_vec.iter().map(|n| n.to_string()).collect::<Vec<_>>().join(", "),
        b_vec.iter().map(|n| n.to_string()).collect::<Vec<_>>().join(", "),
        c_vec.iter().map(|n| n.to_string()).collect::<Vec<_>>().join(", ")
    );
}