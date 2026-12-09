// Import the encodePNG function from the requested JSR module
import { encodePNG } from "jsr:@img/png@0.1.6";

interface R2 { x: number; y: number; }
interface R2C extends R2 { c: number; }
interface ECParam { k: number; nPoints: number; xBox: number; yBox: number; stdv: number; }

/**
 * Standard K-Means++ and clustering logic
 */
function gaussianRandom(mean: number, stdv: number): number {
  const u = 1 - Math.random();
  const v = Math.random();
  const z = Math.sqrt(-2.0 * Math.log(u)) * Math.cos(2.0 * Math.PI * v);
  return z * stdv + mean;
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
  const first = data[Math.floor(Math.random() * data.length)];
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
    const target = Math.random() * sumD2;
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
    let changes = 0;
    for (const p of data) {
      const [cMin] = nearest(p.x, p.y, newMeans);
      if (cMin !== p.c) { changes += 1; p.c = cMin; }
    }
    if (changes === 0) break;
  }
}

/**
 * Visualization using @img/png
 */
async function vis(ec: ECParam, data: R2C[], filename: string): Promise<void> {
  const width = Math.floor(ec.xBox + 2.0 * ec.stdv);
  const height = Math.floor(ec.yBox + 2.0 * ec.stdv);
  
  // --- DIRECTORY FIX ---
  // Ensure the directory exists before writing. 
  // We use recursive: true so it creates the folder if missing.
  const pathParts = filename.split('/');
  if (pathParts.length > 1) {
    const dir = pathParts.slice(0, -1).join('/');
    // @ts-ignore: Deno namespace
    await Deno.mkdir(dir, { recursive: true });
  }

  const buffer = new Uint8Array(width * height * 4);
  buffer.fill(255);

  const colors = Array.from({ length: ec.k }, () => ({
    r: Math.floor(Math.random() * 256),
    g: Math.floor(Math.random() * 256),
    b: Math.floor(Math.random() * 256),
  }));

  for (const p of data) {
    const imx = Math.floor(p.x + ec.stdv);
    const imy = Math.floor(ec.yBox + ec.stdv - p.y);
    if (imx >= 0 && imx < width && imy >= 0 && imy < height) {
      const offset = (imy * width + imx) * 4;
      buffer[offset] = colors[p.c].r;
      buffer[offset + 1] = colors[p.c].g;
      buffer[offset + 2] = colors[p.c].b;
      buffer[offset + 3] = 255;
    }
  }

  const pngData = await encodePNG(buffer, { 
    width, 
    height,
    compression: 0,
    filter: 0,
    interlace: 0
  });

  // @ts-ignore: Deno namespace
  await Deno.writeFile(`${filename}.png`, pngData);
  console.log(`Saved: ${filename}.png`);
}

async function main() {
  const ec: ECParam = { k: 6, nPoints: 30000, xBox: 300.0, yBox: 200.0, stdv: 30.0 };
  const data: R2C[] = [];
  for (let i = 0; i < ec.k; i++) {
    const ox = Math.random() * ec.xBox;
    const oy = Math.random() * ec.yBox;
    for (let j = 0; j < ec.nPoints / ec.k; j++) {
      data.push({ x: gaussianRandom(ox, ec.stdv), y: gaussianRandom(oy, ec.stdv), c: i });
    }
  }

  // Changed from "/rsc/..." to "./rsc/..." to reference the local directory
  await vis(ec, data, "./rsc/origin_ts");
  kmpp(ec.k, data);
  await vis(ec, data, "./rsc/clusters_ts");
}

main();