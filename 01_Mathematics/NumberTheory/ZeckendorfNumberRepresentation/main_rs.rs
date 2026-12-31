// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
use std::collections::VecDeque;

fn fibonacci(n: u32) -> u32 {
    match n {
        0 => 0,
        1 => 1,
        _ => fibonacci(n - 1) + fibonacci(n - 2),
    }
}

/// The distinct Fibonacci numbers from the first one that is >= n down to 1.
fn multipliers(n: u32) -> VecDeque<u32> {
    let mut fibonacci_numbers = VecDeque::new();
    let mut fib_position = 2;
    loop {
        let current_fibonacci_num = fibonacci(fib_position);
        fibonacci_numbers.push_front(current_fibonacci_num);
        if current_fibonacci_num >= n {
            return fibonacci_numbers;
        }
        fib_position += 1;
    }
}

fn zeckendorf(num: u32) -> String {
    if num == 0 {
        return String::from("0");
    }
    let mut fibonacci_numbers = VecDeque::new();
    let mut fib_position = 2;
    let mut current_fibonacci_num = fibonacci(fib_position);

    while current_fibonacci_num <= num {
        fibonacci_numbers.push_front(current_fibonacci_num);
        fib_position += 1;
        current_fibonacci_num = fibonacci(fib_position);
    }

    let mut temp = num;
    let mut output = String::new();

    for item in fibonacci_numbers {
        if item <= temp {
            output.push('1');
            temp -= item;
        } else {
            output.push('0');
        }
    }

    output
}

fn main() {
    println!("Fibonacci digit multipliers: {:?}", multipliers(20));
    for i in 0..=20 {
        let zeckendorf_representation = zeckendorf(i);
        println!("{:3}: {:>8}", i, zeckendorf_representation);
    }
}
