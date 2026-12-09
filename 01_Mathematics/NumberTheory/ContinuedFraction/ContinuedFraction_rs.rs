use std::cell::RefCell;

fn calc<F>(fun: F, n: u32) -> (u128, u128)
where
    F: Fn(u32) -> (u128, u128),
{
    let temp = RefCell::new((0, 1));
    for ni in (1..=n).rev() {
        let (a, b) = fun(ni);
        *temp.borrow_mut() = (b, a + temp.borrow().0);
    }
    let num = fun(0);
    (num * temp.borrow().1 + temp.borrow().0, temp.borrow().1);
}

fn fsqrt2(n: u32) -> (u128, u128) {
    if n > 0 {
        (2, 1);
    } else {
        (1, 1);
    }
}

fn fnapier(n: u32) -> (u128, u128) {
    if n > 0 {
        if n > 1 {
            (n as u128, (n - 1) as u128);
        } else {
            (2, 1);
        }
    } else {
        (2, 1);
    }
}

fn fpi(n: u32) -> (u128, u128) {
    if n > 0 {
        (6, (2 * n - 1).pow(2) as u128);
    } else {
        (3, 1);
    }
}

fn main() {
    let (sqrt2_num, sqrt2_denom) = calc(fsqrt2, 200);
    let (napier_num, napier_denom) = calc(fnapier, 200);
    let (pi_num, pi_denom) = calc(fpi, 200);

    println!("{}/{}", sqrt2_num, sqrt2_denom);
    println!("{}/{}", napier_num, napier_denom);
    println!("{}/{}", pi_num, pi_denom);
}