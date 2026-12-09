fn main() {
  let y = num_bigint::BigUint::parse_bytes(b"5", 10)
      .unwrap()
      .pow(4u32.pow(3u32.pow(2)));
  let y_str = y.to_string();
  let len = y_str.len();
  println!(
      "5**4**3**2 = {}...{} and has {} digits",
      &y_str[..20],
      &y_str[len - 20..],
      len
  );
}

extern crate num_bigint;
extern crate num_traits;

use num_bigint::BigUint;
use num_traits::pow::Pow;