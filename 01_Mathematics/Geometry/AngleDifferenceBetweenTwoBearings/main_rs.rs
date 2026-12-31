---
[dependencies]
---
// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): delta_bearing used rem_euclid(180.0), which does not give the task's -180 to +180 result; it now follows main_py.py (fmod by 360, then fold into -180 <= r < 180, as the Rosetta Code C and Rust solutions do).
fn delta_bearing(b1: f64, b2: f64) -> f64 {
    let r = (b2 - b1) % 360.0;
    if r < -180.0 {
        r + 360.0
    } else if r >= 180.0 {
        r - 360.0
    } else {
        r
    }
}

fn main() {
    let data_set = vec![
        [20.0, 45.0],
        [-45.0, 45.0],
        [-85.0, 90.0],
        [-95.0, 90.0],
        [-45.0, 125.0],
        [-45.0, 145.0],
        [29.4803, -88.6381],
        [-78.3251, -159.036],
        [-70099.74233810938, 29840.67437876723],
        [-165313.6666297357, 33693.9894517456],
        [1174.8380510598456, -154146.66490124757],
        [60175.77306795546, 42213.07192354373],
    ];

    println!(".-------- {} --------.-------- {} --------.-------- {} --------.", "b1", "b2", "db");
    for d in data_set {
        println!("| {:>19.11}| {:>19.11}| {:>19.11}|", d[0], d[1], delta_bearing(d[0], d[1]));
    }
}