import { createCanvas } from "jsr:@gfx/canvas@0.5.8"; 
import { ensureFile } from "jsr:@std/fs@1.0.1";
import currentModulePaths from "npm:current-module-paths@1.1.3";

(async function main() {
    const points: [number, number][] = [];
    for (let y = -15; y <= 15; y++) {
        for (let x = -15; x <= 15; x++) {
            const c = Math.sqrt(x * x + y * y);
            if (c >= 10.0 && c <= 15.0) {
                points.push([x, y]);
            }
        }
    }

    const width = 600;
    const height = 600;
    const canvas = createCanvas(width, height);
    const ctx = canvas.getContext('2d');

    ctx.fillStyle = 'magenta';

    for (let count = 0; count < 100; count++) {
        const [x, y] = points[Math.floor(Math.random() * points.length)];
        ctx.beginPath();
        
        // FIX: Added 'false' as the 6th argument for 'anticlockwise'
        ctx.arc(290 + 19 * x + 5, 290 + 19 * y + 5, 5, 0, 2 * Math.PI, false);
        
        ctx.fill();
    }

    const { __dirname } = currentModulePaths(import.meta.url); 
    const outputPath = `${__dirname}/rsc/Constrained_Random_Circle_ts.png`;

    await ensureFile(outputPath);
    
    // Remember to use .encode() for @gfx/canvas
    const buffer = canvas.encode("png"); 
    await Deno.writeFile(outputPath, buffer);
    
    console.log(`Canvas saved to ${outputPath}`);
})();