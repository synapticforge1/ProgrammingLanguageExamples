---
[dependencies]
---
// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn line_intersect(
    ax1: f64,
    ay1: f64,
    ax2: f64,
    ay2: f64,
    bx1: f64,
    by1: f64,
    bx2: f64,
    by2: f64,
) -> Option<(f64, f64)> {
    // Calculate the denominator
    let d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1);

    if d != 0.0 {
        let u_a = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d;
        let u_b = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d;

        // Check if the intersection point lies within both line segments
        if (0.0..=1.0).contains(&u_a) && (0.0..=1.0).contains(&u_b) {
            let x = ax1 + u_a * (ax2 - ax1);
            let y = ay1 + u_a * (ay2 - ay1);
            return Some((x, y));
        }
    }

    None
}

fn main() {
    let (a, b) = (4.0, 0.0);
    let (c, d) = (6.0, 10.0); // try (6.0, 4.0) for non-intersecting test
    let (e, f) = (0.0, 3.0);
    let (g, h) = (10.0, 7.0);

    match line_intersect(a, b, c, d, e, f, g, h) {
        Some(pt) => println!("{:?}", pt),
        None => println!("No intersection"),
    }
}
