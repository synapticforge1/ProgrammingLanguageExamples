fn main() {
    let test1 = vec![
        vec![25.0, 15.0, -5.0],
        vec![15.0, 18.0, 0.0],
        vec![-5.0, 0.0, 11.0],
    ];
    let test2 = vec![
        vec![18.0, 22.0, 54.0, 42.0],
        vec![22.0, 70.0, 86.0, 62.0],
        vec![54.0, 86.0, 174.0, 134.0],
        vec![42.0, 62.0, 134.0, 106.0],
    ];
    let chol1 = cholesky(&test1);
    let chol2 = cholesky(&test2);
    println!("Test 1: ");
    print_matrix(&test1);
    println!();
    println!("Lower Cholesky 1: ");
    print_matrix(&chol1);
    println!();
    println!("Test 2: ");
    print_matrix(&test2);
    println!();
    println!("Lower Cholesky 2: ");
    print_matrix(&chol2);
}

fn print_matrix(a: &Vec<Vec<f64>>) {
    for row in a {
        println!(
            "{}",
            row.iter()
                .map(|&num| format!("{:9.5}", num))
                .collect::<Vec<String>>()
                .join(",")
        );
    }
}

fn cholesky(a: &Vec<Vec<f64>>) -> Vec<Vec<f64>> {
    let n = a.len();
    let mut ret = vec![vec![0.0; n]; n];
    for r in 0..n {
        for c in 0..=r {
            if c == r {
                let sum: f64 = (0..c).map(|j| ret[c][j] * ret[c][j]).sum();
                ret[c][c] = (a[c][c] - sum).sqrt();
            } else {
                let sum: f64 = (0..c).map(|j| ret[r][j] * ret[c][j]).sum();
                ret[r][c] = 1.0 / ret[c][c] * (a[r][c] - sum);
            }
        }
    }
    ret
}