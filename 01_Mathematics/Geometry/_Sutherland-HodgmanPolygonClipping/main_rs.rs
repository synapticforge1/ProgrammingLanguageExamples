#! rsxtk csrun
---
[package]
edition = "2021"

[dependencies]
slint = { version = "1.9", default-features = true }
---

slint::slint! {
    import { AppWindow } from "rsc/app.slint";
    export { AppWindow }
}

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

fn to_svg_path(points: &[Vec<f64>]) -> String {
    if points.is_empty() { return String::new(); }
    let mut path = format!("M {} {} ", points[0][0], points[0][1]);
    for p in &points[1..] {
        path.push_str(&format!("L {} {} ", p[0], p[1]));
    }
    path.push('Z');
    path
}

fn main() -> Result<(), slint::PlatformError> {
    let sh = SutherlandHodgman::new();
    let (w, h) = sh.get_metrics();
    
    let ui = AppWindow::new()?;
    
    ui.set_win_width(w as f32);
    ui.set_win_height(h as f32);
    
    ui.set_subject_path(to_svg_path(&sh.subject).into());
    ui.set_clipper_path(to_svg_path(&sh.clipper).into());
    ui.set_result_path(to_svg_path(&sh.clip()).into());

    ui.run()
}