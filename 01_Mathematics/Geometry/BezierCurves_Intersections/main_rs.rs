---
[dependencies]
---
// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
#[derive(Clone, Copy)]
struct BernsteinSpline {
    b0: f64,
    b1: f64,
    b2: f64,
}

#[derive(Clone, Copy)]
struct SpowerSpline {
    c0: f64,
    c1: f64,
    c2: f64,
}

#[derive(Clone, Copy)]
struct SpowerCurve {
    x: SpowerSpline,
    y: SpowerSpline,
}

fn bernstein_spline_to_spower(s: BernsteinSpline) -> SpowerSpline {
    SpowerSpline {
        c0: s.b0,
        c1: (2.0 * s.b1) - s.b0 - s.b2,
        c2: s.b2,
    }
}

fn spower_spline_portion(s: SpowerSpline, t0: f64, t1: f64) -> SpowerSpline {
    let t0_t0 = t0 * t0;
    let t0_t1 = t0 * t1;
    let t1_t1 = t1 * t1;
    let c2p1m0 = s.c2 + s.c1 - s.c0;

    SpowerSpline {
        c0: s.c0 + (c2p1m0 * t0) - (s.c1 * t0_t0),
        c1: (s.c1 * t1_t1) - (2.0 * s.c1 * t0_t1) + (s.c1 * t0_t0),
        c2: s.c0 + (c2p1m0 * t1) - (s.c1 * t1_t1),
    }
}

fn spower_curve_portion(c: SpowerCurve, t0: f64, t1: f64) -> SpowerCurve {
    SpowerCurve {
        x: spower_spline_portion(c.x, t0, t1),
        y: spower_spline_portion(c.y, t0, t1),
    }
}

fn flat_enough(c: SpowerCurve, tol: f64) -> bool {
    let cx0 = c.x.c0;
    let cx1 = c.x.c1;
    let cx2 = c.x.c2;
    let cy0 = c.y.c0;
    let cy1 = c.y.c1;
    let cy2 = c.y.c2;

    let dx = cx2 - cx0;
    let dy = cy2 - cy0;
    let error_squared = 0.125 * (cx1 * cx1 + cy1 * cy1);
    let length_squared = dx * dx + dy * dy;

    error_squared <= length_squared * tol * tol
}

fn test_line_segment_intersection(
    ax0: f64, ax1: f64, ay0: f64, ay1: f64,
    bx0: f64, bx1: f64, by0: f64, by1: f64,
) -> (bool, Option<f64>, Option<f64>) {
    let anumer = (bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0;
    let bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
    let denom = (ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0);

    if denom.abs() < 1e-10 {
        return (false, None, None);
    }

    let ta = anumer / denom;
    let tb = bnumer / denom;
    let they_intersect = (0.0..=1.0).contains(&ta) && (0.0..=1.0).contains(&tb);

    if they_intersect {
        let x = (1.0 - ta) * ax0 + ta * ax1;
        let y = (1.0 - ta) * ay0 + ta * ay1;
        (they_intersect, Some(x), Some(y))
    } else {
        (they_intersect, None, None)
    }
}

fn too_close(x: f64, y: f64, xs: &[f64], ys: &[f64], num_points: usize, spacing: f64) -> bool {
    for i in 0..num_points {
        if (x - xs[i]).abs() < spacing && (y - ys[i]).abs() < spacing {
            return true;
        }
    }
    false
}

fn recursion(
    tp0: f64,
    tp1: f64,
    tq0: f64,
    tq1: f64,
    p: SpowerCurve,
    q: SpowerCurve,
    tol: f64,
    spacing: f64,
    max_points: usize,
    xs: &mut [f64],
    ys: &mut [f64],
    num_points: &mut usize,
) {
    if *num_points == max_points {
        return;
    }

    let p_portion = spower_curve_portion(p, tp0, tp1);
    let q_portion = spower_curve_portion(q, tq0, tq1);

    if !flat_enough(p_portion, tol) {
        let tp_half = 0.5 * (tp0 + tp1);
        if !flat_enough(q_portion, tol) {
            let tq_half = 0.5 * (tq0 + tq1);
            recursion(tp0, tp_half, tq0, tq_half, p, q, tol, spacing, max_points, xs, ys, num_points);
            recursion(tp0, tp_half, tq_half, tq1, p, q, tol, spacing, max_points, xs, ys, num_points);
            recursion(tp_half, tp1, tq0, tq_half, p, q, tol, spacing, max_points, xs, ys, num_points);
            recursion(tp_half, tp1, tq_half, tq1, p, q, tol, spacing, max_points, xs, ys, num_points);
        } else {
            recursion(tp0, tp_half, tq0, tq1, p, q, tol, spacing, max_points, xs, ys, num_points);
            recursion(tp_half, tp1, tq0, tq1, p, q, tol, spacing, max_points, xs, ys, num_points);
        }
    } else if !flat_enough(q_portion, tol) {
        let tq_half = 0.5 * (tq0 + tq1);
        recursion(tp0, tp1, tq0, tq_half, p, q, tol, spacing, max_points, xs, ys, num_points);
        recursion(tp0, tp1, tq_half, tq1, p, q, tol, spacing, max_points, xs, ys, num_points);
    } else {
        let (they_intersect, x_opt, y_opt) = test_line_segment_intersection(
            p_portion.x.c0, p_portion.x.c2, p_portion.y.c0, p_portion.y.c2,
            q_portion.x.c0, q_portion.x.c2, q_portion.y.c0, q_portion.y.c2,
        );

        if they_intersect {
            if let (Some(x), Some(y)) = (x_opt, y_opt) {
                if !too_close(x, y, xs, ys, *num_points, spacing) {
                    xs[*num_points] = x;
                    ys[*num_points] = y;
                    *num_points += 1;
                }
            }
        }
    }
}

fn find_intersections(
    p: SpowerCurve,
    q: SpowerCurve,
    flatness_tolerance: f64,
    point_spacing: f64,
    max_points: usize,
) -> (Vec<f64>, Vec<f64>) {
    let mut xs = vec![0.0; max_points];
    let mut ys = vec![0.0; max_points];
    let mut num_points = 0;

    recursion(
        0.0,
        1.0,
        0.0,
        1.0,
        p,
        q,
        flatness_tolerance,
        point_spacing,
        max_points,
        &mut xs,
        &mut ys,
        &mut num_points,
    );

    xs.truncate(num_points);
    ys.truncate(num_points);
    (xs, ys)
}

fn main() {
    let b_px = BernsteinSpline {
        b0: -1.0,
        b1: 0.0,
        b2: 1.0,
    };
    let b_py = BernsteinSpline {
        b0: 0.0,
        b1: 10.0,
        b2: 0.0,
    };
    let b_qx = BernsteinSpline {
        b0: 2.0,
        b1: -8.0,
        b2: 2.0,
    };
    let b_qy = BernsteinSpline {
        b0: 1.0,
        b1: 2.0,
        b2: 3.0,
    };

    let px = bernstein_spline_to_spower(b_px);
    let py = bernstein_spline_to_spower(b_py);
    let qx = bernstein_spline_to_spower(b_qx);
    let qy = bernstein_spline_to_spower(b_qy);

    let p = SpowerCurve { x: px, y: py };
    let q = SpowerCurve { x: qx, y: qy };

    let flatness_tolerance = 0.001;
    let point_spacing = 0.000001;
    let max_points = 10;

    let (xs, ys) = find_intersections(p, q, flatness_tolerance, point_spacing, max_points);

    for i in 0..xs.len() {
        println!("({:.6}, {:.6})", xs[i], ys[i]);
    }
}