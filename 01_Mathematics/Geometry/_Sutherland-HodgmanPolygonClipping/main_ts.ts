// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D16): prints the clipped polygon's vertices (each value rounded to 14 significant digits, D74) and writes plot.svg (subject blue, clip polygon red, result green) instead of opening a slint window; the slint and path imports are gone.
// Changed (D92): Node's standard library replaces Deno's.
import { writeFileSync } from "node:fs";

class SutherlandHodgman {
    public subject = [[50, 150], [200, 50], [350, 150], [350, 300], [250, 300], [200, 250], [150, 350], [100, 250], [100, 200]];
    public clipper = [[100, 100], [300, 100], [300, 300], [100, 300]];
    public result: number[][] = [];

    constructor() {
        this.clipPolygon();
    }

    private clipPolygon(): void {
        this.result = [...this.subject];
        const len = this.clipper.length;
        for (let i = 0; i < len; i++) {
            const len2 = this.result.length;
            const input = this.result;
            this.result = [];
            const a = this.clipper[(i + len - 1) % len];
            const b = this.clipper[i];
            for (let j = 0; j < len2; j++) {
                const p = input[(j + len2 - 1) % len2];
                const q = input[j];
                if (this.isInside(a, b, q)) {
                    if (!this.isInside(a, b, p)) this.result.push(this.intersection(a, b, p, q));
                    this.result.push(q);
                } else if (this.isInside(a, b, p)) this.result.push(this.intersection(a, b, p, q));
            }
        }
    }

    private isInside(a: number[], b: number[], c: number[]): boolean {
        return (b[0] - a[0]) * (c[1] - a[1]) > (b[1] - a[1]) * (c[0] - a[0]);
    }

    private intersection(a: number[], b: number[], p: number[], q: number[]): number[] {
        const a1 = b[1] - a[1], b1 = a[0] - b[0], c1 = a1 * a[0] + b1 * a[1];
        const a2 = q[1] - p[1], b2 = p[0] - q[0], c2 = a2 * p[0] + b2 * p[1];
        const d = a1 * b2 - a2 * b1;
        return [(b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d];
    }

    public getBounds() {
        const allPoints = [...this.subject, ...this.clipper];
        const xCoords = allPoints.map(p => p[0]);
        const yCoords = allPoints.map(p => p[1]);
        const minX = Math.min(...xCoords), maxX = Math.max(...xCoords);
        const minY = Math.min(...yCoords), maxY = Math.max(...yCoords);
        return {
            width: maxX - minX + 100,
            height: maxY - minY + 100,
            centerX: (minX + maxX) / 2,
            centerY: (minY + maxY) / 2
        };
    }
}

// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
    const s = String(Number(x.toPrecision(14)));
    return /[.e]/.test(s) ? s : s + '.0';
}

// hundredths as an integer, so every language writes the same text: 116.67
function svgNum(x: number): string {
    const n = Math.floor(x * 100 + 0.5);
    return `${Math.floor(n / 100)}.${String(n % 100).padStart(2, '0')}`;
}

function toSvgPath(points: number[][]): string {
    if (points.length === 0) return "";
    return `M ${svgNum(points[0][0])} ${svgNum(points[0][1])} ` + points.slice(1).map(p => `L ${svgNum(p[0])} ${svgNum(p[1])}`).join(" ") + " Z";
}

const sh = new SutherlandHodgman();
const bounds = sh.getBounds();

console.log("Clipped polygon:");
for (const p of sh.result) console.log(`(${fmt(p[0])}, ${fmt(p[1])})`);

const w = bounds.width, h = bounds.height;
const lines = [
    `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">`,
    `<rect width="${w}" height="${h}" fill="white"/>`,
    `<path d="${toSvgPath(sh.subject)}" fill="none" stroke="blue" stroke-width="2"/>`,
    `<path d="${toSvgPath(sh.clipper)}" fill="none" stroke="red" stroke-width="2"/>`,
    `<path d="${toSvgPath(sh.result)}" fill="green" fill-opacity="0.4" stroke="green" stroke-width="1"/>`,
    `</svg>`,
];
writeFileSync("plot.svg", lines.join("\n") + "\n");
console.log("Wrote plot.svg");
