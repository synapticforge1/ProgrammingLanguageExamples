// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code JavaScript solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { writeFileSync } from "node:fs";

// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.

const W = 60, H = 60, N = 12;
let state = 1;
function nextValue(limit: number): number {
    state = Number((BigInt(state) * 48271n) % 2147483647n);
    return state % limit;
}

const nx: number[] = [], ny: number[] = [], nr: number[] = [], ng: number[] = [], nb: number[] = [];
for (let i = 0; i < N; i++) {
    nx.push(nextValue(W));
    ny.push(nextValue(H));
    nr.push(nextValue(256));
    ng.push(nextValue(256));
    nb.push(nextValue(256));
}

const lines = ["P3", `${W} ${H}`, "255"];
for (let y = 0; y < H; y++) {
    const row: string[] = [];
    for (let x = 0; x < W; x++) {
        let dmin = (nx[0] - x) ** 2 + (ny[0] - y) ** 2;
        let j = 0;
        for (let i = 1; i < N; i++) {
            const d = (nx[i] - x) ** 2 + (ny[i] - y) ** 2;
            if (d < dmin) {
                dmin = d;
                j = i;
            }
        }
        row.push(`${nr[j]} ${ng[j]} ${nb[j]}`);
    }
    lines.push(row.join(" "));
}
writeFileSync("voronoi.ppm", lines.join("\n") + "\n");
console.log(`Wrote voronoi.ppm with ${N} sites`);
