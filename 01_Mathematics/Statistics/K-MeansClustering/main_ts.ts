// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29, D84): random values come from the shared minstd generator (state starts at 1) instead of Math.random; writes the plain-text PPM files origin.ppm and clusters.ppm (colour values 0 to 9) instead of PNG files, so it needs no JSR module, and prints size and checksum of each.
// Changed: a normal value is the sum of 12 uniform values minus 6 (no log and cos), and each coordinate is rounded to 1/16, so no result depends on the last bits of a number; prints the two tables that main_py.py prints.
// Changed (D92): Node's standard library replaces Deno's.
import { writeFile } from "node:fs/promises";

interface R2 { x: number; y: number; }
interface R2C extends R2 { c: number; }
interface ECParam { k: number; nPoints: number; xBox: number; yBox: number; stdv: number; }

let state = 1;

function nextState(): number {
  state = state * 48271 % 2147483647;
  return state;
}

function random(): number {
  return nextState() / 2147483647;
}

/**
 * Standard K-Means++ and clustering logic
 */
function gaussianRandom(mean: number, stdv: number): number {
  let total = 0;
  for (let i = 0; i < 12; i++) total += nextState();
  return (total / 2147483647 - 6) * stdv + mean;
}

function toGrid(v: number): number {
  return Math.floor(v * 16 + 0.5) / 16;
}

function nearest(px: number, py: number, means: R2[]): [number, number] {
  let iMin = 0;
  let dMin = Math.sqrt((px - means[0].x) ** 2 + (py - means[0].y) ** 2);
  for (let i = 1; i < means.length; i++) {
    const d = Math.sqrt((px - means[i].x) ** 2 + (py - means[i].y) ** 2);
    if (d < dMin) { dMin = d; iMin = i; }
  }
  return [iMin, dMin];
}

function kmpp(k: number, data: R2C[]): void {
  const seeds: R2[] = [];
  const first = data[nextState() % data.length];
  seeds.push({ x: first.x, y: first.y });

  for (let s = 1; s < k; s++) {
    const d2: number[] = [];
    let sumD2 = 0;
    for (const p of data) {
      const [, dMin] = nearest(p.x, p.y, seeds);
      const distSq = dMin * dMin;
      d2.push(distSq);
      sumD2 += distSq;
    }
    const target = random() * sumD2;
    let currentSum = 0;
    let selectedIdx = 0;
    for (let i = 0; i < d2.length; i++) {
      currentSum += d2[i];
      if (currentSum >= target) { selectedIdx = i; break; }
    }
    seeds.push({ x: data[selectedIdx].x, y: data[selectedIdx].y });
  }

  for (const p of data) p.c = nearest(p.x, p.y, seeds)[0];

  while (true) {
    const [newMeans] = centroids(k, data);
    let changes = 0;
    for (const p of data) {
      const [cMin] = nearest(p.x, p.y, newMeans);
      if (cMin !== p.c) { changes += 1; p.c = cMin; }
    }
    if (changes === 0) break;
  }
}

/**
 * The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0
 */
function centroids(k: number, data: R2C[]): [R2[], number[]] {
  const newMeans: R2[] = Array.from({ length: k }, () => ({ x: 0, y: 0 }));
  const mLen: number[] = Array(k).fill(0);
  for (const p of data) {
    newMeans[p.c].x += p.x;
    newMeans[p.c].y += p.y;
    mLen[p.c] += 1;
  }
  for (let i = 0; i < k; i++) {
    if (mLen[i] > 0) { newMeans[i].x /= mLen[i]; newMeans[i].y /= mLen[i]; }
  }
  return [newMeans, mLen];
}

/**
 * Visualization as a plain-text PPM
 */
async function vis(ec: ECParam, data: R2C[], filename: string): Promise<void> {
  const width = Math.floor(ec.xBox + 2.0 * ec.stdv);
  const height = Math.floor(ec.yBox + 2.0 * ec.stdv);

  const buffer = new Uint8Array(width * height * 3);
  buffer.fill(9);

  const colors = Array.from({ length: ec.k }, () => ({
    r: nextState() % 10,
    g: nextState() % 10,
    b: nextState() % 10,
  }));

  for (const p of data) {
    const imx = Math.floor(p.x + ec.stdv);
    const imy = Math.floor(ec.yBox + ec.stdv - p.y);
    if (imx >= 0 && imx < width && imy >= 0 && imy < height) {
      const offset = (imy * width + imx) * 3;
      buffer[offset] = colors[p.c].r;
      buffer[offset + 1] = colors[p.c].g;
      buffer[offset + 2] = colors[p.c].b;
    }
  }

  let text = `P3\n${width} ${height}\n9\n`;
  for (let y = 0; y < height; y++) {
    text += buffer.subarray(y * width * 3, (y + 1) * width * 3).join(" ") + "\n";
  }
  const checksum = buffer.reduce((total, v) => (total * 31 + v) % 1000003, 0);

  await writeFile(filename, text);
  console.log(`Wrote ${filename}: ${width}x${height}, checksum ${checksum}`);
}

function fixed(v: number, width: number): string {
  return v.toFixed(1).padStart(width);
}

async function main() {
  const ec: ECParam = { k: 6, nPoints: 30000, xBox: 300.0, yBox: 200.0, stdv: 30.0 };
  const data: R2C[] = [];
  const origins: R2[] = [];
  for (let i = 0; i < ec.k; i++) {
    const ox = random() * ec.xBox;
    const oy = random() * ec.yBox;
    origins.push({ x: ox, y: oy });
    for (let j = 0; j < ec.nPoints / ec.k; j++) {
      data.push({ x: toGrid(gaussianRandom(ox, ec.stdv)), y: toGrid(gaussianRandom(oy, ec.stdv)), c: i });
    }
  }

  await vis(ec, data, "origin.ppm");
  console.log("\nData set origins:\n    x      y");
  for (const o of origins) console.log(`${fixed(o.x, 5)}  ${fixed(o.y, 5)}`);

  kmpp(ec.k, data);

  console.log("\nCluster centroids, mean distance from centroid, number of points:");
  console.log("    x      y  distance  points");
  const [cent, cLen] = centroids(ec.k, data);
  const dist: number[] = Array(ec.k).fill(0);
  for (const p of data) dist[p.c] += nearest(p.x, p.y, [cent[p.c]])[1];
  for (let i = 0; i < ec.k; i++) {
    const mean = cLen[i] > 0 ? dist[i] / cLen[i] : 0;
    console.log(`${fixed(cent[i].x, 5)}  ${fixed(cent[i].y, 5)}  ${fixed(mean, 8)}  ${String(cLen[i]).padStart(6)}`);
  }
  console.log();
  await vis(ec, data, "clusters.ppm");
}

main();
