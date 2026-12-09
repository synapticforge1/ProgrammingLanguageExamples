use std::cmp::Ordering;

fn length(ax: f64, ay: f64) -> f64 {
    ax.abs().max(ay.abs())
}

fn compare_lengths(ax: f64, ay: f64, bx: f64, by: f64) -> i32 {
    let len_a = length(ax, ay);
    let len_b = length(bx, by);
    match len_a.partial_cmp(&len_b) {
        Some(Ordering::Less) => -1,
        Some(Ordering::Greater) => 1,
        _ => 0,
    }
}

fn rectangles_overlap(a0: &Point, a1: &Point, b0: &Point, b1: &Point) -> bool {
    (a0.x.min(a1.x) <= b0.x.max(b1.x))
        && (b0.x.min(b1.x) <= a0.x.max(a1.x))
        && (a0.y.min(a1.y) <= b0.y.max(b1.y))
        && (b0.y.min(b1.y) <= a0.y.max(a1.y))
}

fn segment_parameters(a0: &Point, a1: &Point, b0: &Point, b1: &Point) -> Option<(f64, f64)> {
    let axdiff = a1.x - a0.x;
    let aydiff = a1.y - a0.y;
    let bxdiff = b1.x - b0.x;
    let bydiff = b1.y - b0.y;
    let denom = (axdiff * bydiff) - (aydiff * bxdiff);
    let anumer = (bxdiff * a0.y) - (bydiff * a0.x) + (b0.x * b1.y) - (b1.x * b0.y);
    let ta = anumer / denom;
    if (0.0..=1.0).contains(&ta) {
        let bnumer = -((axdiff * b0.y) - (aydiff * b0.x) + (a0.x * a1.y) - (a1.x * a0.y));
        let tb = bnumer / denom;
        if (0.0..=1.0).contains(&tb) {
            Some((ta, tb))
        } else {
            None
        }
    } else {
        None
    }
}

#[derive(Debug)]
struct Point {
    x: f64,
    y: f64,
}

struct SPower {
    c0: f64,
    c1: f64,
    c2: f64,
}

impl SPower {
    fn val(&self, t: f64) -> f64 {
        (self.c0 + (self.c1 * t)) * (1.0 - t) + (self.c2 * t)
    }

    fn center_coef(&self, t0: f64, t1: f64) -> f64 {
        self.c1 * ((t1 - t0 - t0) * t1 + (t0 * t0))
    }

    fn critical_points(&self) -> Vec<f64> {
        let mut critpoints = Vec::new();
        if self.c1 != 0.0 {
            if self.c0 == self.c2 {
                critpoints.push(0.5);
            } else {
                let t = (0.5 * (self.c2 + self.c1 - self.c0)) / self.c1;
                if (0.0..1.0).contains(&t) {
                    critpoints.push(t);
                }
            }
        }
        critpoints
    }
}

struct Curve {
    x: SPower,
    y: SPower,
}

impl Curve {
    fn from_controls(ctl0: &Point, ctl1: &Point, ctl2: &Point) -> Curve {
        let c0x = ctl0.x;
        let c0y = ctl0.y;
        let c1x = (2.0 * ctl1.x) - ctl0.x - ctl2.x;
        let c1y = (2.0 * ctl1.y) - ctl0.y - ctl2.y;
        let c2x = ctl2.x;
        let c2y = ctl2.y;
        Curve {
            x: SPower { c0: c0x, c1: c1x, c2: c2x },
            y: SPower { c0: c0y, c1: c1y, c2: c2y },
        }
    }

    fn val(&self, t: f64) -> Point {
        Point {
            x: self.x.val(t),
            y: self.y.val(t),
        }
    }

    fn critical_points(&self) -> Vec<f64> {
        let mut critpoints = self.x.critical_points();
        critpoints.extend(self.y.critical_points());
        critpoints.sort_by(|a, b| a.partial_cmp(b).unwrap());
        critpoints
    }
}

struct Portion {
    curve: Curve,
    t0: f64,
    t1: f64,
    endpt0: Point,
    endpt1: Point,
}

impl Portion {
    const DEFAULT_NUM_PIECES: i32 = 2;

    fn flat_enough(&self, tol: f64) -> bool {
        let xcentercoef = self.curve.x.center_coef(self.t0, self.t1);
        let ycentercoef = self.curve.y.center_coef(self.t0, self.t1);
        let xlen = self.endpt1.x - self.endpt0.x;
        let ylen = self.endpt1.y - self.endpt0.y;
        compare_lengths(0.25 * xcentercoef, 0.25 * ycentercoef, tol * xlen, tol * ylen) <= 0
    }

    fn split(&self, num_pieces: i32) -> Vec<Portion> {
        assert!(num_pieces >= 2);
        let k = 1.0 / num_pieces as f64;
        let ts: Vec<f64> = (1..num_pieces)
            .map(|i| (1.0 - (k * i as f64)) * self.t0 + (k * i as f64) * self.t1)
            .collect();
        let vals: Vec<Point> = ts.iter().map(|&t| self.curve.val(t)).collect();
        let ts = [self.t0].iter().chain(ts.iter()).chain([self.t1].iter()).copied().collect();
        let vals = [self.endpt0].iter().chain(vals.iter()).chain([self.endpt1].iter()).copied().collect();
        ts.windows(2)
            .zip(vals.windows(2))
            .map(|(ts, vals)| Portion {
                curve: self.curve.clone(),
                t0: ts[0],
                t1: ts[1],
                endpt0: vals[0],
                endpt1: vals[1],
            })
            .collect()
    }
}

fn find_intersections(p: &Curve, q: &Curve, tol: f64) -> Vec<(f64, f64)> {
    let mut intersections = Vec::new();
    let mut workload = Vec::new();
    let tp = {
        let mut tp = p.critical_points();
        tp.push(0.0);
        tp.push(1.0);
        tp.sort_by(|a, b| a.partial_cmp(b).unwrap());
        tp
    };
    let tq = {
        let mut tq = q.critical_points();
        tq.push(0.0);
        tq.push(1.0);
        tq.sort_by(|a, b| a.partial_cmp(b).unwrap());
        tq
    };
    for i in 0..tp.len() - 1 {
        for j in 0..tq.len() - 1 {
            let pportion = Portion {
                curve: p.clone(),
                t0: tp[i],
                t1: tp[i + 1],
                endpt0: p.val(tp[i]),
                endpt1: p.val(tp[i + 1]),
            };
            let qportion = Portion {
                curve: q.clone(),
                t0: tq[j],
                t1: tq[j + 1],
                endpt0: q.val(tq[j]),
                endpt1: q.val(tq[j + 1]),
            };
            if rectangles_overlap(&pportion.endpt0, &pportion.endpt1, &qportion.endpt0, &qportion.endpt1) {
                if pportion.flat_enough(tol) {
                    if qportion.flat_enough(tol) {
                        if let Some((tp, tq)) = segment_parameters(&pportion.endpt0, &pportion.endpt1, &qportion.endpt0, &qportion.endpt1) {
                            let tp = (1.0 - tp) * pportion.t0 + tp * pportion.t1;
                            let tq = (1.0 - tq) * qportion.t0 + tq * qportion.t1;
                            intersections.push((tp, tq));
                        }
                    } else {
                        workload.extend(qportion.split(Portion::DEFAULT_NUM_PIECES));
                    }
                } else if qportion.flat_enough(tol) {
                    workload.extend(pportion.split(Portion::DEFAULT_NUM_PIECES));
                } else {
                    workload.extend(pportion.split(Portion::DEFAULT_NUM_PIECES).into_iter().flat_map(|pport| {
                        qportion.split(Portion::DEFAULT_NUM_PIECES).into_iter().map(move |qport| (pport.clone(), qport))
                    }));
                }
            }
        }
    }
    while !workload.is_empty() {
        let (pportion, qportion) = workload.pop().unwrap();
        if rectangles_overlap(&pportion.endpt0, &pportion.endpt1, &qportion.endpt0, &qportion.endpt1) {
            if pportion.flat_enough(tol) {
                if qportion.flat_enough(tol) {
                    if let Some((tp, tq)) = segment_parameters(&pportion.endpt0, &pportion.endpt1, &qportion.endpt0, &qportion.endpt1) {
                        let tp = (1.0 - tp) * pportion.t0 + tp * pportion.t1;
                        let tq = (1.0 - tq) * qportion.t0 + tq * qportion.t1;
                        intersections.push((tp, tq));
                    }
                } else {
                    workload.extend(qportion.split(Portion::DEFAULT_NUM_PIECES));
                }
            } else if qportion.flat_enough(tol) {
                workload.extend(pportion.split(Portion::DEFAULT_NUM_PIECES));
            } else {
                workload.extend(pportion.split(Portion::DEFAULT_NUM_PIECES).into_iter().flat_map(|pport| {
                    qportion.split(Portion::DEFAULT_NUM_PIECES).into_iter().map(move |qport| (pport.clone(), qport))
                }));
            }
        }
    }
    intersections
}

fn main() {
    let flatness_tolerance = 0.0001;
    let minimum_spacing = 0.000001;
    let p = Curve::from_controls(
        &Point { x: -1.0, y: 0.0 },
        &Point { x: 0.0, y: 10.0 },
        &Point { x: 1.0, y: 0.0 },
    );
    let q = Curve::from_controls(
        &Point { x: 2.0, y: 1.0 },
        &Point { x: -8.0, y: 2.0 },
        &Point { x: 2.0, y: 3.0 },
    );
    let mut intersections = Vec::new();
    for (tp, tq) in find_intersections(&p, &q, flatness_tolerance) {
        let pval = p.val(tp);
        let qval = q.val(tq);
        if intersections.iter().all(|&(t, ref intersection)| {
            minimum_spacing <= length(pval.x - intersection.1.x, pval.y - intersection.1.y)
                && minimum_spacing <= length(qval.x - intersection.3.x, qval.y - intersection.3.y)
        }) {
            intersections.push((tp, pval, tq, qval));
        }
    }
    println!();
    println!("          convex up                {}", "                   convex left");
    for &(tp, ref pointp, tq, ref pointq) in &intersections {
        println!(
            " {:11.8}   ({:11.8}, {:11.8})     {:11.8}   ({:11.8}, {:11.8})",
            tp, pointp.x, pointp.y, tq, pointq.x, pointq.y
        );
    }
    println!();
}


