import slint from "npm:slint-ui@1.16.1";
import { fromFileUrl, join } from 'jsr:@std/path@1.1.4';

const __dirname = fromFileUrl(new URL(".", import.meta.url));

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

function toSvgPath(points: number[][]): string {
    if (points.length === 0) return "";
    return `M ${points[0][0]} ${points[0][1]} ` + points.slice(1).map(p => `L ${p[0]} ${p[1]}`).join(" ") + " Z";
}

const sh = new SutherlandHodgman();
const bounds = sh.getBounds();
const uiPath = join(__dirname, "rsc", "app.slint");
const ui = slint.loadFile(uiPath);
const window = new ui.AppWindow();

window.win_width = bounds.width;
window.win_height = bounds.height;
window.subject_path = toSvgPath(sh.subject);
window.clipper_path = toSvgPath(sh.clipper);
window.result_path = toSvgPath(sh.result);

await window.run();