// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");

const x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
const y10 = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800];

function plot(path, x, y10) {
  const px = x.map((xi) => 40 + 36 * xi);
  const py = y10.map((yi) => 260 - Math.floor((yi * 12 + 50) / 100));
  const lines = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">',
    '<rect width="400" height="300" fill="white"/>',
    '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>',
    '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>',
  ];
  for (const xi of x) {
    lines.push(`<text x="${40 + 36 * xi}" y="276" font-size="11" text-anchor="middle">${xi}</text>`);
  }
  for (let v = 0; v <= 200; v += 50) {
    lines.push(`<text x="34" y="${260 - Math.floor((v * 12) / 10) + 4}" font-size="11" text-anchor="end">${v}</text>`);
  }
  lines.push(`<polyline fill="none" stroke="blue" points="${px.map((a, i) => `${a},${py[i]}`).join(" ")}"/>`);
  px.forEach((a, i) => lines.push(`<circle cx="${a}" cy="${py[i]}" r="3" fill="red"/>`));
  lines.push("</svg>");
  fs.writeFileSync(path, lines.join("\n") + "\n");
}

plot("plot.svg", x, y10);
console.log(`Wrote plot.svg with ${x.length} points`);
