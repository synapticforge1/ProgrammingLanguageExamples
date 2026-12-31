---
[dependencies]
---
// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (the Rosetta Code Rust solution is a fragment for triangle meshes that lacks its vector operators and a main, so it cannot run). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.

type Point = [f64; 3];

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr; zero prints as 0.0
fn fmt(x: f64) -> String {
    if x == 0.0 {
        return "0.0".to_string();
    }
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
fn subdivide(pts: &[Point], faces: &[[usize; 4]]) -> (Vec<Point>, Vec<[usize; 4]>) {
    let np = pts.len();
    let nf = faces.len();

    // face point: average of the face's points
    let mut fp: Vec<Point> = vec![[0.0; 3]; nf];
    for f in 0..nf {
        for j in 0..3 {
            let mut s = 0.0;
            for k in 0..4 {
                s += pts[faces[f][k]][j];
            }
            fp[f][j] = s / 4.0;
        }
    }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    let mut keys: Vec<usize> = Vec::new();
    for f in 0..nf {
        for k in 0..4 {
            let a = faces[f][k];
            let b = faces[f][(k + 1) % 4];
            keys.push((a.min(b) * 1000 + a.max(b)) * 1000 + f);
        }
    }
    keys.sort();
    let mut elo: Vec<usize> = Vec::new();
    let mut ehi: Vec<usize> = Vec::new();
    let mut ec: Vec<Point> = Vec::new();
    let mut ep: Vec<Point> = Vec::new();
    let mut i = 0;
    while i < keys.len() {
        let lo = keys[i] / 1000000;
        let hi = keys[i] / 1000 % 1000;
        let f1 = keys[i] % 1000;
        let f2;
        if i + 1 < keys.len() && keys[i + 1] / 1000 == keys[i] / 1000 {
            f2 = keys[i + 1] % 1000;
            i += 2;
        } else {
            f2 = f1;
            i += 1;
        }
        let mut c = [0.0; 3];
        let mut p = [0.0; 3];
        for j in 0..3 {
            let s = pts[lo][j] + pts[hi][j];
            c[j] = s / 2.0;
            let t = fp[f1][j] + fp[f2][j];
            let cfp = t / 2.0;
            let u = c[j] + cfp;
            p[j] = u / 2.0;
        }
        elo.push(lo);
        ehi.push(hi);
        ec.push(c);
        ep.push(p);
    }
    let ne = elo.len();

    // sums of the face points and of the edge centers around each point
    let mut tf: Vec<Point> = vec![[0.0; 3]; np];
    let mut te: Vec<Point> = vec![[0.0; 3]; np];
    let mut cf = vec![0usize; np];
    let mut ce = vec![0usize; np];
    for f in 0..nf {
        for k in 0..4 {
            let v = faces[f][k];
            for j in 0..3 {
                tf[v][j] = tf[v][j] + fp[f][j];
            }
            cf[v] += 1;
        }
    }
    for e in 0..ne {
        for v in [elo[e], ehi[e]] {
            for j in 0..3 {
                te[v][j] = te[v][j] + ec[e][j];
            }
            ce[v] += 1;
        }
    }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    let mut new_p: Vec<Point> = Vec::new();
    for v in 0..np {
        let n = cf[v] as f64;
        let m1 = (n - 3.0) / n;
        let m2 = 1.0 / n;
        let m3 = 2.0 / n;
        let mut q = [0.0; 3];
        for j in 0..3 {
            let afp = tf[v][j] / cf[v] as f64;
            let ame = te[v][j] / ce[v] as f64;
            let p1 = pts[v][j] * m1;
            let p2 = afp * m2;
            let p3 = ame * m3;
            let p4 = p1 + p2;
            q[j] = p4 + p3;
        }
        new_p.push(q);
    }
    new_p.extend(fp.iter());
    new_p.extend(ep.iter());

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    let mut new_f: Vec<[usize; 4]> = Vec::new();
    for f in 0..nf {
        let mut q = [0usize; 4];
        let mut ed = [0usize; 4];
        for k in 0..4 {
            let a = faces[f][k];
            let b = faces[f][(k + 1) % 4];
            let (lo, hi) = (a.min(b), a.max(b));
            q[k] = a;
            for e in 0..ne {
                if elo[e] == lo && ehi[e] == hi {
                    ed[k] = np + nf + e;
                    break;
                }
            }
        }
        for k in 0..4 {
            new_f.push([q[k], ed[k], np + f, ed[(k + 3) % 4]]);
        }
    }
    (new_p, new_f)
}

fn main() {
    let mut points: Vec<Point> = vec![
        [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
        [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0],
    ];
    let mut faces: Vec<[usize; 4]> = vec![
        [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4],
    ];
    println!("Catmull-Clark subdivision of a cube, 2 iterations");
    for i in 0..2 {
        let (p, f) = subdivide(&points, &faces);
        points = p;
        faces = f;
        println!("iteration {}: {} points, {} faces", i + 1, points.len(), faces.len());
    }
    println!("points");
    for (i, p) in points.iter().enumerate() {
        println!("{} {} {} {}", i, fmt(p[0]), fmt(p[1]), fmt(p[2]));
    }
    println!("faces");
    for (i, f) in faces.iter().enumerate() {
        println!("{} {} {} {} {}", i, f[0], f[1], f[2], f[3]);
    }
}
