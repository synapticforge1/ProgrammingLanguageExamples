---
[dependencies]
---
// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the "down to" line has two spaces like main_py.py. Changed (D74): the bounding box and each area estimate print rounded to 14 significant digits (fmt), so that every language's float printing agrees.
// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

struct VdcGen {
    base: f64,
    n: u64,
}

impl VdcGen {
    fn new(base: u32) -> Self {
        Self {
            base: base as f64,
            n: 0,
        }
    }
}

impl Iterator for VdcGen {
    type Item = f64;

    fn next(&mut self) -> Option<Self::Item> {
        let mut vdc = 0.0;
        let mut denom = 1.0;
        let mut temp = self.n;

        while temp > 0 {
            denom *= self.base;
            let remainder = (temp % (self.base as u64)) as f64;
            temp /= self.base as u64;
            vdc += remainder / denom;
        }

        self.n += 1;
        Some(vdc)
    }
}

type Circle = (f64, f64, f64);

fn bounding_box(circles: &[Circle]) -> (f64, f64, f64, f64) {
    let mut minx = f64::INFINITY;
    let mut maxx = f64::NEG_INFINITY;
    let mut miny = f64::INFINITY;
    let mut maxy = f64::NEG_INFINITY;

    for &(x, y, r) in circles {
        minx = minx.min(x - r);
        maxx = maxx.max(x + r);
        miny = miny.min(y - r);
        maxy = maxy.max(y + r);
    }
    (minx, maxx, miny, maxy)
}

fn circle_is_in_circle(c1: Circle, c2: Circle) -> bool {
    let (x1, y1, r1) = c1;
    let (x2, y2, r2) = c2;
    let dx = x2 - x1;
    let dy = y2 - y1;
    // Note: Rust requires explicit typing for squared logic
    dx * dx + dy * dy <= (r1 - r2) * (r1 - r2)
}

fn remove_covered_circles(circles: &mut Vec<Circle>) {
    let mut i = 0;
    // Use .len() instead of .length()
    while i < circles.len() {
        let c1 = circles[i];
        let mut j = circles.len() - 1;
        while j > i {
            if circle_is_in_circle(c1, circles[j]) {
                circles.remove(j);
            }
            j -= 1;
        }
        i += 1;
    }
}

fn main() {
    let mut circles: Vec<Circle> = vec![
        (1.6417233788, 1.6121789534, 0.0848270516),
        (-1.4944608174, 1.2077959613, 1.1039549836),
        (0.6110294452, -0.6907087527, 0.9089162485),
        (0.3844862411, 0.2923344616, 0.2375743054),
        (-0.2495892950, -0.3832854473, 1.0845181219),
        (1.7813504266, 1.6178237031, 0.8162655711),
        (-0.1985249206, -0.8343333301, 0.0538864941),
        (-1.7011985145, -0.1263820964, 0.4776976918),
        (-0.4319462812, 1.4104420482, 0.7886291537),
        (0.2178372997, -0.9499557344, 0.0357871187),
        (-0.6294854565, -1.3078893852, 0.7653357688),
        (1.7952608455, 0.6281269104, 0.2727652452),
        (1.4168575317, 1.0683357171, 1.1016025378),
        (1.4637371396, 0.9463877418, 1.1846214562),
        (-0.5263668798, 1.7315156631, 1.4428514068),
        (-1.2197352481, 0.9144146579, 1.0727263474),
        (-0.1389358881, 0.1092805780, 0.7350208828),
        (1.5293954595, 0.0030278255, 1.2472867347),
        (-0.5258728625, 1.3782633069, 1.3495508831),
        (-0.1403562064, 0.2437382535, 1.3804956588),
        (0.8055826339, -0.0482092025, 0.3327165165),
        (-0.6311979224, 0.7184578971, 0.2491045282),
        (1.4685857879, -0.8347049536, 1.3670667538),
        (-0.6855727502, 1.6465021616, 1.0593087096),
        (0.0152957411, 0.0638919221, 0.9771215985),
    ];

    // Sort by radius descending
    circles.sort_by(|a, b| b.2.partial_cmp(&a.2).unwrap());

    println!("Originally {} circles", circles.len());
    let bbox = bounding_box(&circles);
    println!("Bounding box: ({}, {}, {}, {})", fmt(bbox.0), fmt(bbox.1), fmt(bbox.2), fmt(bbox.3));

    remove_covered_circles(&mut circles);
    println!(
        "  down to {}  due to some being wholly covered by others",
        circles.len()
    );

    let (minx, maxx, miny, maxy) = bounding_box(&circles);
    let circles2: Vec<(f64, f64, f64)> = circles
        .iter()
        .map(|&(x, y, r)| (x - minx, y - miny, r * r))
        .collect();

    let scalex = maxx - minx;
    let scaley = maxy - miny;

    let mut pcount: u64 = 0;
    let mut inside: u64 = 0;
    let mut last_area_str = String::new();

    let mut gen2 = VdcGen::new(2);
    let mut gen3 = VdcGen::new(3);

    loop {
        pcount += 1;
        let px = gen2.next().unwrap();
        let py = gen3.next().unwrap();

        let px_scaled = px * scalex;
        let py_scaled = py * scaley;

        for &(cx, cy, cr2) in &circles2 {
            let dx = px_scaled - cx;
            let dy = py_scaled - cy;
            if dx * dx + dy * dy <= cr2 {
                inside += 1;
                break;
            }
        }

        if pcount % 100_000 == 0 {
            let area = (inside as f64 / pcount as f64) * scalex * scaley;
            let current_area_str = format!("{:.4}", area);

            println!("Points: {:>8}, Area estimate: {}", pcount, fmt(area));

            if current_area_str == last_area_str {
                println!("The value has settled to {}", current_area_str);
                break;
            }
            last_area_str = current_area_str;
        }
    }
}
