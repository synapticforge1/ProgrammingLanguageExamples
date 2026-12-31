---
[dependencies]
---
// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): "LineString [[0, 0], [2, -0.1], ...]", whole numbers without ".0" (to_string builds the text with Display instead of {:?}).
struct LineString {
    coordinates: Vec<Vec<f64>>,
}

impl LineString {
    fn new(coords: Vec<Vec<f64>>) -> Self {
        LineString {
            coordinates: coords,
        }
    }

    fn simplify(&self, tolerance: f64, _preserve_topology: bool) -> LineString {
        if self.coordinates.len() <= 2 {
            return LineString::new(self.coordinates.clone());
        }

        fn simplify_dp(coords: &Vec<Vec<f64>>, start: usize, end: usize, tol: f64) -> Vec<usize> {
            let mut max_distance = 0.0;
            let mut index = 0;

            for i in (start + 1)..end {
                let distance = perpendicular_distance(&coords[i], &coords[start], &coords[end]);
                if distance > max_distance {
                    max_distance = distance;
                    index = i;
                }
            }

            if max_distance > tol {
                let mut results1 = simplify_dp(coords, start, index, tol);
                let results2 = simplify_dp(coords, index, end, tol);

                results1.pop();
                results1.extend(results2);
                results1
            } else {
                vec![start, end]
            }
        }

        let simplified_indices =
            simplify_dp(&self.coordinates, 0, self.coordinates.len() - 1, tolerance);
        let new_coords = simplified_indices
            .into_iter()
            .map(|i| self.coordinates[i].clone())
            .collect();

        LineString::new(new_coords)
    }

    fn to_string(&self) -> String {
        // f64 Display prints 0.0 as 0 and -0.1 as -0.1, like Python's json.dumps for these values
        let pts: Vec<String> = self.coordinates.iter().map(|p| format!("[{}, {}]", p[0], p[1])).collect();
        format!("LineString [{}]", pts.join(", "))
    }
}

fn perpendicular_distance(point: &[f64], line_start: &[f64], line_end: &[f64]) -> f64 {
    let dx = line_end[0] - line_start[0];
    let dy = line_end[1] - line_start[1];

    let mag = (dx * dx + dy * dy).sqrt();
    if mag > 0.0 {
        return ((point[1] - line_start[1]) * dx - (point[0] - line_start[0]) * dy).abs() / mag;
    }
    0.0
}

fn main() {
    let coords = vec![
        vec![0.0, 0.0],
        vec![1.0, 0.1],
        vec![2.0, -0.1],
        vec![3.0, 5.0],
        vec![4.0, 6.0],
        vec![5.0, 7.0],
        vec![6.0, 8.1],
        vec![7.0, 9.0],
        vec![8.0, 9.0],
        vec![9.0, 9.0],
    ];
    let line = LineString::new(coords);
    println!("{}", line.simplify(1.0, false).to_string());
}
