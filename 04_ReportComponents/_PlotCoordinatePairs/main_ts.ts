// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D16): plots the task's data and writes plot.svg instead of opening a Deno webview.
// Changed (D92): Node's standard library replaces Deno's.
import { writeFileSync } from "node:fs";

// 1. Generate Data (y held as integer tenths so all arithmetic is integer)
const xData: number[] = Array.from({ length: 10 }, (_, i) => i);
const yData: number[] = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800];

// 2. Prepare the SVG
const px = xData.map((x) => 40 + 36 * x);
const py = yData.map((y) => 260 - Math.floor((y * 12 + 50) / 100));

const lines: string[] = [
  '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">',
  '<rect width="400" height="300" fill="white"/>',
  '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>',
  '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>',
];
for (const x of xData) {
  lines.push(`<text x="${40 + 36 * x}" y="276" font-size="11" text-anchor="middle">${x}</text>`);
}
for (let v = 0; v <= 200; v += 50) {
  lines.push(`<text x="34" y="${260 - Math.floor((v * 12) / 10) + 4}" font-size="11" text-anchor="end">${v}</text>`);
}
lines.push(`<polyline fill="none" stroke="blue" points="${px.map((a, i) => `${a},${py[i]}`).join(" ")}"/>`);
px.forEach((a, i) => lines.push(`<circle cx="${a}" cy="${py[i]}" r="3" fill="red"/>`));
lines.push("</svg>");

// 3. Output
writeFileSync("plot.svg", lines.join("\n") + "\n");
console.log(`Wrote plot.svg with ${xData.length} points`);
