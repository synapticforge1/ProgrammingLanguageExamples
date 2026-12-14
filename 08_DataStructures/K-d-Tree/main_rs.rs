// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder (a delta_bearing program); replaced with the Rosetta Code K-d tree solution.
// The tree is built as in the RC solution (quickselect, with a fixed middle pivot instead of a random one). The
// search is Moore's table 6.4, as in main_py.py, so that the visited-node count is the same in every language
// (the RC search counts nodes differently). Coordinates are f64, as in the other languages.
use std::cmp::Ordering;
use std::cmp::Ordering::Less;

#[derive(Clone, PartialEq, Debug)]
struct Point {
    pub coords: Vec<f64>,
}

impl Point {
    /// Square of the euclidean distance.
    fn sqd(&self, q: &Point) -> f64 {
        let mut sum = 0.0;
        for (a, b) in self.coords.iter().zip(q.coords.iter()) {
            let d = a - b;
            sum += d * d;
        }
        sum
    }

    fn fmt(&self) -> String {
        let parts: Vec<String> = self.coords.iter().map(|c| format!("{:.6}", c)).collect();
        format!("[{}]", parts.join(", "))
    }
}

struct KDTreeNode {
    point: Point,
    dim: usize,
    left: Option<Box<KDTreeNode>>,
    right: Option<Box<KDTreeNode>>,
}

impl KDTreeNode {
    /// Create a new KDTreeNode around the `dim`th dimension.
    pub fn new(points: &mut [Point], dim: usize) -> KDTreeNode {
        let points_len = points.len();
        if points_len == 1 {
            return KDTreeNode {
                point: points[0].clone(),
                dim,
                left: None,
                right: None,
            };
        }

        // Split around the median
        let pivot = quickselect_by(points, points_len / 2, &|a, b| {
            a.coords[dim].partial_cmp(&b.coords[dim]).unwrap()
        });

        let left = Some(Box::new(KDTreeNode::new(
            &mut points[0..points_len / 2],
            (dim + 1) % pivot.coords.len(),
        )));
        let right = if points.len() >= 3 {
            Some(Box::new(KDTreeNode::new(
                &mut points[points_len / 2 + 1..points_len],
                (dim + 1) % pivot.coords.len(),
            )))
        } else {
            None
        };

        KDTreeNode {
            point: pivot,
            dim,
            left,
            right,
        }
    }
}

/// Moore's table 6.4: nearest point, its squared distance and the count of nodes visited.
fn nn<'a>(
    kd: &'a Option<Box<KDTreeNode>>,
    target: &Point,
    max_dist_sqd: f64,
) -> (Option<&'a Point>, f64, usize) {
    let node = match kd {
        None => return (None, f64::INFINITY, 0),
        Some(n) => n,
    };
    let s = node.dim;
    let pivot = &node.point;
    let (nearer, further) = if target.coords[s] <= pivot.coords[s] {
        (&node.left, &node.right)
    } else {
        (&node.right, &node.left)
    };
    let (mut nearest, mut dist_sqd, nv) = nn(nearer, target, max_dist_sqd);
    let mut nodes_visited = 1 + nv;

    let mut max_d = if dist_sqd < max_dist_sqd { dist_sqd } else { max_dist_sqd };
    let mut d = pivot.coords[s] - target.coords[s];
    d *= d;
    if d > max_d {
        return (nearest, dist_sqd, nodes_visited);
    }
    d = pivot.sqd(target);
    if d < dist_sqd {
        nearest = Some(pivot);
        dist_sqd = d;
        max_d = dist_sqd;
    }
    let (temp_nearest, temp_sqd, nv2) = nn(further, target, max_d);
    nodes_visited += nv2;
    if temp_sqd < dist_sqd {
        nearest = temp_nearest;
        dist_sqd = temp_sqd;
    }
    (nearest, dist_sqd, nodes_visited)
}

fn show_nearest(heading: &str, tree: &Option<Box<KDTreeNode>>, p: &Point) {
    let (point, dist_sqd, n_visited) = nn(tree, p, f64::INFINITY);
    println!("{}:", heading);
    println!("Point:            {}", p.fmt());
    println!("Nearest neighbor: {}", point.unwrap().fmt());
    println!("Distance:         {:.6}", dist_sqd.sqrt());
    println!("Nodes visited:    {}", n_visited);
    println!();
}

// minstd generator (start 1), so every language gets the same points.
struct Rng {
    state: u64,
}

impl Rng {
    fn next(&mut self) -> f64 {
        self.state = self.state * 48271 % 2147483647;
        self.state as f64 / 2147483647.0
    }

    fn point(&mut self) -> Point {
        Point {
            coords: (0..3).map(|_| self.next()).collect(),
        }
    }
}

pub fn main() {
    // Wikipedia example data
    let mut wp_points: Vec<Point> = [
        [2.0, 3.0],
        [5.0, 4.0],
        [9.0, 6.0],
        [4.0, 7.0],
        [8.0, 1.0],
        [7.0, 2.0],
    ]
    .iter()
    .map(|x| Point { coords: x.to_vec() })
    .collect();
    let wp_tree = Some(Box::new(KDTreeNode::new(&mut wp_points, 0)));
    let wp_target = Point {
        coords: vec![9.0, 2.0],
    };
    show_nearest("Wikipedia example data", &wp_tree, &wp_target);

    // 1000 random 3D points
    let mut rng = Rng { state: 1 };
    let mut random_points: Vec<Point> = (0..1000).map(|_| rng.point()).collect();
    let random_tree = Some(Box::new(KDTreeNode::new(&mut random_points, 0)));
    let random_target = rng.point();
    show_nearest("k-d tree with 1000 random 3D points", &random_tree, &random_target);
}

fn quickselect_by<T>(arr: &mut [T], position: usize, cmp: &dyn Fn(&T, &T) -> Ordering) -> T
where
    T: Clone,
{
    // A fixed middle pivot replaces the RC solution's random one, so runs are repeatable.
    let mut pivot_index = arr.len() / 2;
    // Need to wrap in another closure or we get ownership complaints.
    pivot_index = partition_by(arr, pivot_index, &|a: &T, b: &T| cmp(a, b));
    let array_len = arr.len();
    match position.cmp(&pivot_index) {
        Ordering::Equal => arr[position].clone(),
        Ordering::Less => quickselect_by(&mut arr[0..pivot_index], position, cmp),
        Ordering::Greater => quickselect_by(
            &mut arr[pivot_index + 1..array_len],
            position - pivot_index - 1,
            cmp,
        ),
    }
}

fn partition_by<T>(arr: &mut [T], pivot_index: usize, cmp: &dyn Fn(&T, &T) -> Ordering) -> usize {
    let array_len = arr.len();
    arr.swap(pivot_index, array_len - 1);
    let mut store_index = 0;
    for i in 0..array_len - 1 {
        if cmp(&arr[i], &arr[array_len - 1]) == Less {
            arr.swap(i, store_index);
            store_index += 1;
        }
    }
    arr.swap(array_len - 1, store_index);
    store_index
}
