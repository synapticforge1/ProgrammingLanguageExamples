---
[dependencies]
---
struct SdState {
    sum: f64,
    sum2: f64,
    n: u32,
}

static mut SD_STATE: SdState = SdState {
    sum: 0.0,
    sum2: 0.0,
    n: 0,
};

fn sd(x: f64) -> f64 {
    unsafe {
        SD_STATE.sum += x;
        SD_STATE.sum2 += x * x;
        SD_STATE.n += 1;

        let sum = SD_STATE.sum;
        let sum2 = SD_STATE.sum2;
        let n = SD_STATE.n as f64;

        (sum2 / n - sum * sum / n / n).sqrt()
    }
}

fn main() {
    let values = [2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0];
    for &value in &values {
        println!("{}, {}", value, sd(value));
    }
}