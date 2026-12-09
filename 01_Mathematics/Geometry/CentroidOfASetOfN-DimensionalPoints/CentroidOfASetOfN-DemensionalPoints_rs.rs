use std::fmt::Display;

fn centroid<T>(pts: &[Vec<T>]) 
where
    T: Default + Display + From<f64> + Copy + std::ops::Add<Output = T> + std::ops::Div<Output = T>,
{
    let n = pts.len();
    let d = if n > 0 { pts[0].len() } else { 0 };
    let mut ctr: Vec<T> = vec![T::from(0.0); d];

    for j in 0..d {
        ctr[j] = pts.iter().map(|p| p[j]).fold(T::from(0.0), |acc, x| acc + x) / T::from(n as f64);
    }

    println!(
        "{:?} => Centroid: {:?}",
        pts,
        ctr.iter().map(|&x| x.to_string()).collect::<Vec<_>>().join(", ")
    );
}

fn main() {
    let pts1 = vec![vec![1.0], vec![2.0], vec![3.0]];
    let pts2 = vec![vec![8.0, 2.0], vec![0.0, 0.0]];
    let pts3 = vec![vec![5.0, 5.0, 0.0], vec![10.0, 10.0, 0.0]];
    let pts4 = vec![vec![1.0, 3.1, 6.5], vec![-2.0, -5.0, 3.4], vec![-7.0, -4.0, 9.0], vec![2.0, 0.0, 3.0]];
    let pts5 = vec![vec![0.0, 0.0, 0.0, 0.0, 1.0], vec![0.0, 0.0, 0.0, 1.0, 0.0], vec![0.0, 0.0, 1.0, 0.0, 0.0], vec![0.1, 0.0, 0.0, 0.0]];

    centroid(&pts1);
    centroid(&pts2);
    centroid(&pts3);
    centroid(&pts4);
    centroid(&pts5);
}