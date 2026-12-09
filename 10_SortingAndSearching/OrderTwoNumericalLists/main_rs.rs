---
[dependencies]
---
// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn compare_lists<T: PartialOrd>(list1: &[T], list2: &[T]) -> i32 {
    for i in 0..list1.len() {
        if list2.len() == i {
            return 1;
        }
        if list1[i] < list2[i] {
            return -1;
        }
        if list1[i] > list2[i] {
            return 1;
        }
    }
    if list1.len() == list2.len() {
        0
    } else {
        -1
    }
}

fn main() {
    let lists = vec![
        vec![1, 2, 3, 4, 5],
        vec![1, 2, 1, 5, 2, 2],
        vec![1, 2, 1, 5, 2],
        vec![1, 2, 1, 5, 2],
        vec![1, 2, 1, 3, 2],
        vec![1, 2, 0, 4, 4, 0, 0, 0],
        vec![1, 2, 0, 4, 4, 1, 0, 0],
    ];

    for (i, lst) in lists.iter().enumerate() {
        println!("list{} : {:?}", i + 1, lst);
    }
    println!();

    for i in 0..lists.len() - 1 {
        let result = compare_lists(&lists[i], &lists[i + 1]);
        // Updated to print boolean like Python
        println!("list{} > list{} = {}", i + 1, i + 2, if result > 0 { "True" } else { "False" });
    }
}