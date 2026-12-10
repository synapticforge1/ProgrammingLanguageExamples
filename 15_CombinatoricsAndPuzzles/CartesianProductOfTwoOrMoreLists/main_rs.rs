---
[dependencies]
---
// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn cartesian_product(lists: Vec<Vec<i32>>) -> Vec<Vec<i32>> {
    let mut res: Vec<Vec<i32>> = Vec::new();
    let mut list_iter = lists.into_iter();
    if let Some(first_list) = list_iter.next() {
        for &i in &first_list {
            res.push(vec![i]);
        }
    }
    for l in list_iter {
        let mut tmp: Vec<Vec<i32>> = Vec::new();
        for r in res.iter() {
            for &el in &l {
                let mut tmp_el = r.clone();
                tmp_el.push(el);
                tmp.push(tmp_el);
            }
        }
        res = tmp;
    }
    res
}

fn main() {
    let cases: Vec<Vec<Vec<i32>>> = vec![
        vec![vec![1, 2], vec![3, 4]],
        vec![vec![3, 4], vec![1, 2]],
        vec![vec![1, 2], vec![]],
        vec![vec![], vec![1, 2]],
        vec![vec![1776, 1789], vec![7, 12], vec![4, 14, 23], vec![0, 1]],
        vec![vec![1, 2, 3], vec![30], vec![500, 100]],
        vec![vec![1, 2, 3], vec![], vec![500, 100]],
    ];
    for case_ in cases {
        let case_str: String = case_.iter().map(|arr| format!("{:?}", arr)).collect::<Vec<_>>().join(" x ");
        let product = cartesian_product(case_);
        let json_like: String = format!("{:?}", product);
        println!("{}\n{}\n", case_str, json_like);
    }
}