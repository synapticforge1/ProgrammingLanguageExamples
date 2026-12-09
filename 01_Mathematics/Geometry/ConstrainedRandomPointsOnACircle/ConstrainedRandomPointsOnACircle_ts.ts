#! deno run
import { createCanvas } from 'npm:canvas';
import { writeFileSync } from 'node:fs';
import { exec } from 'node:child_process';

class Point {
    constructor(public x: number, public y: number) {}
}

const points: Point[] = [];
let i = 0;
for (let y = -15; y <= 15; y++) {
    for (let x = -15; x <= 15 && i < 404; x++) {
        const c = Math.sqrt(x * x + y * y);
        if (10 <= c && c <= 15) {
            points[i++] = new Point(x, y);
        }
    }
}

const canvas = createCanvas(600, 600);
const ctx = canvas.getContext('2d');
ctx.fillStyle = 'magenta';

const r = Math.random;
for (let count = 0; count < 100; count++) {
    const p = points[Math.floor(r() * 404)];
    ctx.beginPath();
    ctx.ellipse(290 + 19 * p.x, 290 + 19 * p.y, 5, 5, 0, 0, 2 * Math.PI);
    ctx.fill();
}

const filename = 'ConstrainedRandomCircle.png';
const buffer = canvas.toBuffer('image/png');
writeFileSync(filename, buffer);

exec(`open ${filename}`, (error, stdout, stderr) => {
    if (error) {
        console.error(`exec error: ${error}`);
        return;
    }
    console.log(`stdout: ${stdout}`);
    console.error(`stderr: ${stderr}`);
});