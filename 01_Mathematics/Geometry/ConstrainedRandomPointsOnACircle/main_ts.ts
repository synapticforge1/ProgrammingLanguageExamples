// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D84): writes the 31x31 grid (one pixel per cell, magenta on black) as the plain-text PPM circle.ppm instead of a 600x600 canvas PNG.
// Changed (D29): the points come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404) instead of Math.random.
// Changed (D92): Node's standard library replaces Deno's.
import { writeFileSync } from "node:fs";

const points: [number, number][] = [];
for (let y = -15; y <= 15; y++) {
    for (let x = -15; x <= 15; x++) {
        const r2 = x * x + y * y; // 10 <= sqrt(x^2 + y^2) <= 15, in integers
        if (r2 >= 100 && r2 <= 225) {
            points.push([x, y]);
        }
    }
}

const grid: number[][] = Array.from({ length: 31 }, () => new Array(31).fill(0));
let state = 1;
for (let count = 0; count < 100; count++) {
    state = Number((BigInt(state) * 48271n) % 2147483647n);
    const [x, y] = points[state % points.length];
    grid[y + 15][x + 15] = 1;
}

const lines = ["P3", "31 31", "255"];
let distinct = 0;
for (const row of grid) {
    lines.push(row.map((v) => { distinct += v; return v ? "255 0 255" : "0 0 0"; }).join(" "));
}
writeFileSync("circle.ppm", lines.join("\n") + "\n");
console.log(`Wrote circle.ppm with ${distinct} distinct points`);
