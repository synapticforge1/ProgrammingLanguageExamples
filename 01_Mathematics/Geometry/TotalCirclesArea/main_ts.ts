// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): the bounding box prints as a Python-style tuple and it and each area estimate are rounded to 14 significant digits (fmt), so that every language's float printing agrees.
// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
    const s = String(Number(x.toPrecision(14)));
    return /[.e]/.test(s) ? s : s + ".0";
}

function* vdcgen(base: number = 2): Generator<number> {
    let n = 0;
    while (true) {
        let vdc = 0;
        let denom = 1;
        let temp = n;
        while (temp > 0) {
            denom *= base;
            const remainder = temp % base;
            temp = Math.floor(temp / base);
            vdc += remainder / denom;
        }
        yield vdc;
        n++;
    }
}

function* vdc_2d(): Generator<[number, number]> {
    const gen2 = vdcgen(2);
    const gen3 = vdcgen(3);
    while (true) {
        yield [gen2.next().value!, gen3.next().value!];
    }
}

type Circle = [number, number, number];

function bounding_box(circles: Circle[]): [number, number, number, number] {
    let minx = Infinity, maxx = -Infinity, miny = Infinity, maxy = -Infinity;
    for (const [x, y, r] of circles) {
        minx = Math.min(minx, x - r);
        maxx = Math.max(maxx, x + r);
        miny = Math.min(miny, y - r);
        maxy = Math.max(maxy, y + r);
    }
    return [minx, maxx, miny, maxy];
}

function circle_is_in_circle(c1: Circle, c2: Circle): boolean {
    const [x1, y1, r1] = c1;
    const [x2, y2, r2] = c2;
    const dx = x2 - x1;
    const dy = y2 - y1;
    return dx * dx + dy * dy <= (r1 - r2) * (r1 - r2);
}

function remove_covered_circles(circles: Circle[]): void {
    for (let i = 0; i < circles.length; i++) {
        const c1 = circles[i];
        for (let j = circles.length - 1; j > i; j--) {
            if (circle_is_in_circle(c1, circles[j])) {
                circles.splice(j, 1);
            }
        }
    }
}

function main() {
    let circles: Circle[] = [
        [1.6417233788,  1.6121789534, 0.0848270516],
        [-1.4944608174,  1.2077959613, 1.1039549836],
        [0.6110294452, -0.6907087527, 0.9089162485],
        [0.3844862411,  0.2923344616, 0.2375743054],
        [-0.2495892950, -0.3832854473, 1.0845181219],
        [1.7813504266,  1.6178237031, 0.8162655711],
        [-0.1985249206, -0.8343333301, 0.0538864941],
        [-1.7011985145, -0.1263820964, 0.4776976918],
        [-0.4319462812,  1.4104420482, 0.7886291537],
        [0.2178372997, -0.9499557344, 0.0357871187],
        [-0.6294854565, -1.3078893852, 0.7653357688],
        [1.7952608455,  0.6281269104, 0.2727652452],
        [1.4168575317,  1.0683357171, 1.1016025378],
        [1.4637371396,  0.9463877418, 1.1846214562],
        [-0.5263668798,  1.7315156631, 1.4428514068],
        [-1.2197352481,  0.9144146579, 1.0727263474],
        [-0.1389358881,  0.1092805780, 0.7350208828],
        [1.5293954595,  0.0030278255, 1.2472867347],
        [-0.5258728625,  1.3782633069, 1.3495508831],
        [-0.1403562064,  0.2437382535, 1.3804956588],
        [0.8055826339, -0.0482092025, 0.3327165165],
        [-0.6311979224,  0.7184578971, 0.2491045282],
        [1.4685857879, -0.8347049536, 1.3670667538],
        [-0.6855727502,  1.6465021616, 1.0593087096],
        [0.0152957411,  0.0638919221, 0.9771215985],
    ];
    
    circles.sort((a, b) => b[2] - a[2]);

    console.log(`Originally ${circles.length} circles`);
    console.log(`Bounding box: (${bounding_box(circles).map(fmt).join(", ")})`);
    remove_covered_circles(circles);
    console.log(`  down to ${circles.length}  due to some being wholly covered by others`);
    
    const [minx, maxx, miny, maxy] = bounding_box(circles);
    const circles2: [number, number, number][] = circles.map(([x, y, r]) => [x - minx, y - miny, r*r]);
    const [scalex, scaley] = [maxx - minx, maxy - miny];
    let [pcount, inside, last] = [0, 0, ''];
    
    for (const [px, py] of vdc_2d()) {
        pcount++;
        const [px_scaled, py_scaled] = [px * scalex, py * scaley];
        for (const [cx, cy, cr2] of circles2) {
            const dx = px_scaled - cx;
            const dy = py_scaled - cy;
            if (dx * dx + dy * dy <= cr2) {
                inside++;
                break;
            }
        }
        if (pcount % 100000 === 0) {
            const area = (inside/pcount) * scalex * scaley;
            console.log(`Points: ${pcount.toString().padStart(8)}, Area estimate: ${fmt(area)}`);
            const this_area = area.toFixed(4);
            if (this_area === last) {
                break;
            } else {
                last = this_area;
            }
        }
    }
    console.log(`The value has settled to ${last}`);
}

main();

