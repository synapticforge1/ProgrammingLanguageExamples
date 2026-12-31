#! rsxtk csrun
---
[dependencies]
---
// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D16): prints the clipped polygon's vertices (each value rounded to 14 significant digits, D74) and writes plot.svg (subject blue, clip polygon red, result green) instead of opening a slint window; the slint dependency is gone.

struct SutherlandHodgman {
    subject: Vec<Vec<f64>>,
    clipper: Vec<Vec<f64>>,
}

impl SutherlandHodgman {
    fn new() -> Self {
        Self {
            subject: vec![
                vec![50.0, 150.0], vec![200.0, 50.0], vec![350.0, 150.0],
                vec![350.0, 300.0], vec![250.0, 300.0], vec![200.0, 250.0],
                vec![150.0, 350.0], vec![100.0, 250.0], vec![100.0, 200.0],
            ],
            clipper: vec![
                vec![100.0, 100.0], vec![300.0, 100.0], 
                vec![300.0, 300.0], vec![100.0, 300.0]
            ],
        }
    }

    fn clip(&self) -> Vec<Vec<f64>> {
        let mut result = self.subject.clone();
        let len = self.clipper.len();
        for i in 0..len {
            let input = result;
            result = Vec::new();
            let a = &self.clipper[(i + len - 1) % len];
            let b = &self.clipper[i];
            for j in 0..input.len() {
                let p = &input[(j + input.len() - 1) % input.len()];
                let q = &input[j];
                if self.is_inside(a, b, q) {
                    if !self.is_inside(a, b, p) {
                        result.push(self.get_intersection(a, b, p, q));
                    }
                    result.push(q.clone());
                } else if self.is_inside(a, b, p) {
                    result.push(self.get_intersection(a, b, p, q));
                }
            }
        }
        result
    }

    fn is_inside(&self, a: &[f64], b: &[f64], c: &[f64]) -> bool {
        (b[0] - a[0]) * (c[1] - a[1]) > (b[1] - a[1]) * (c[0] - a[0])
    }

    fn get_intersection(&self, a: &[f64], b: &[f64], p: &[f64], q: &[f64]) -> Vec<f64> {
        let (a1, b1) = (b[1] - a[1], a[0] - b[0]);
        let c1 = a1 * a[0] + b1 * a[1];
        let (a2, b2) = (q[1] - p[1], p[0] - q[0]);
        let c2 = a2 * p[0] + b2 * p[1];
        let d = a1 * b2 - a2 * b1;
        vec![(b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d]
    }

    fn get_metrics(&self) -> (f64, f64) {
        let all_pts: Vec<_> = self.subject.iter().chain(self.clipper.iter()).collect();
        let min_x = all_pts.iter().map(|p| p[0]).fold(f64::INFINITY, f64::min);
        let max_x = all_pts.iter().map(|p| p[0]).fold(f64::NEG_INFINITY, f64::max);
        let min_y = all_pts.iter().map(|p| p[1]).fold(f64::INFINITY, f64::min);
        let max_y = all_pts.iter().map(|p| p[1]).fold(f64::NEG_INFINITY, f64::max);
        (max_x - min_x + 100.0, max_y - min_y + 100.0)
    }
}

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

// hundredths as an integer, so every language writes the same text: 116.67
fn svg_num(x: f64) -> String {
    let n = (x * 100.0 + 0.5).floor() as i64;
    format!("{}.{:02}", n / 100, n % 100)
}

fn to_svg_path(points: &[Vec<f64>]) -> String {
    if points.is_empty() { return String::new(); }
    let mut path = format!("M {} {} ", svg_num(points[0][0]), svg_num(points[0][1]));
    for p in &points[1..] {
        path.push_str(&format!("L {} {} ", svg_num(p[0]), svg_num(p[1])));
    }
    path.push('Z');
    path
}

fn main() {
    let sh = SutherlandHodgman::new();
    let (w, h) = sh.get_metrics();
    let result = sh.clip();

    println!("Clipped polygon:");
    for p in &result {
        println!("({}, {})", fmt(p[0]), fmt(p[1]));
    }

    let (w, h) = (w as i64, h as i64);
    let lines = vec![
        format!("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{w}\" height=\"{h}\" viewBox=\"0 0 {w} {h}\">"),
        format!("<rect width=\"{w}\" height=\"{h}\" fill=\"white\"/>"),
        format!("<path d=\"{}\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>", to_svg_path(&sh.subject)),
        format!("<path d=\"{}\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>", to_svg_path(&sh.clipper)),
        format!("<path d=\"{}\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>", to_svg_path(&result)),
        "</svg>".to_string(),
    ];
    std::fs::write("plot.svg", lines.join("\n") + "\n").unwrap();
    println!("Wrote plot.svg");
}
