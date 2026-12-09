fn no_args() {}

fn main() {
    no_args();

    fn fixed_args(x: i32, y: i32) {
        println!("x={:?}, y={:?}", x, y);
    }

    fixed_args(1, 2);
    fixed_args(2, 1);

    let myargs = (1, 2);
    fixed_args(myargs.0, myargs.1);

    fn opt_args(x: i32) {
        println!("{}", x);
    }

    opt_args(1);
    opt_args(3.141 as i32);

    fn var_args(v: Vec<i32>) {
        println!("{:?}", v);
    }

    var_args(vec![1, 2, 3]);
    var_args(vec![1, (2, 3).0]); // Tuples need to be handled differently in Rust
    var_args(vec![]);

    fixed_args(1, 2);

    if true {
        no_args();
    }

    assert!(no_args().is_none());

    fn return_something() -> i32 {
        1
    }
    let x = return_something();

    fn is_builtin(x: fn(i32, i32) -> i32) {
        println!("{}", std::any::type_name::<fn(i32, i32) -> i32>().contains("builtin"));
    }

    is_builtin(i32::pow);
    is_builtin(is_builtin as fn(fn(i32, i32) -> i32));

    fn takes_anything(args: Vec<i32>, kwargs: std::collections::HashMap<String, i32>) {
        for each in args {
            println!("{}", each);
        }
        for (key, value) in &kwargs {
            println!("{}:{}", key, value);
        }

        // wrapped_fn(args, kwargs); // Rust does not support calling functions like this
    }
}