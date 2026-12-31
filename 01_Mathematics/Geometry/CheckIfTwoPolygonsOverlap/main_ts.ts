// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: overlap prints True/False like main_py.py (the standard, D5), not true/false.
interface Vector2 {
        x: number;
        y: number;
}

interface Projection {
        min: number;
        max: number;
}

function dot(v1: Vector2, v2: Vector2): number {
        return v1.x * v2.x + v1.y * v2.y;
}

function getAxes(poly: number[][], axes: Vector2[]): void {
        for (let i = 0; i < poly.length; i++) {
        const vector1: Vector2 = { x: poly[i][0], y: poly[i][1] };
        const j = (i + 1 === poly.length) ? 0 : i + 1;
        const vector2: Vector2 = { x: poly[j][0], y: poly[j][1] };
        const edge: Vector2 = { x: vector1.x - vector2.x, y: vector1.y - vector2.y };
        axes[i] = { x: -edge.y, y: edge.x };
        }
}

function projectOntoAxis(poly: number[][], axis: Vector2): Projection {
        const vector0: Vector2 = { x: poly[0][0], y: poly[0][1] };
        let min = dot(axis, vector0);
        let max = min;
        for (let i = 1; i < poly.length; i++) {
        const vector: Vector2 = { x: poly[i][0], y: poly[i][1] };
        const p = dot(axis, vector);
        if (p < min) {
                min = p;
        } else if (p > max) {
                max = p;
        }
        }
        return { min, max };
}

function projectionsOverlap(proj1: Projection, proj2: Projection): boolean {
        if (proj1.max < proj2.min) return false;
        if (proj2.max < proj1.min) return false;
        return true;
}

function polygonsOverlap(poly1: number[][], poly2: number[][]): boolean {
        const axes1: Vector2[] = new Array(poly1.length).fill(null).map(() => ({ x: 0, y: 0 }));
        const axes2: Vector2[] = new Array(poly2.length).fill(null).map(() => ({ x: 0, y: 0 }));
        getAxes(poly1, axes1);
        getAxes(poly2, axes2);
        for (const axis of axes1) {
        const proj1 = projectOntoAxis(poly1, axis);
        const proj2 = projectOntoAxis(poly2, axis);
        if (!projectionsOverlap(proj1, proj2)) return false;
        }
        for (const axis of axes2) {
        const proj1 = projectOntoAxis(poly1, axis);
        const proj2 = projectOntoAxis(poly2, axis);
        if (!projectionsOverlap(proj1, proj2)) return false;
        }
        return true;
}

function Poly(poly: number[][]): string {
        let output = "{";
        for (let i = 0; i < poly.length; i++) {
        output += `{${poly[i][0]}, ${poly[i][1]}}`;
        if (i < poly.length - 1) output += ", ";
        }
        output += "}";
        return output;
}

(function main() {
        const poly1 = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]];
        const poly2 = [[4, 0], [4, 2], [5, 4], [6, 2], [6, 0]];
        const poly3 = [[1, 0], [1, 2], [5, 4], [9, 2], [9, 0]];

        console.log(`poly1 = ${Poly(poly1)}, \npoly2 = ${Poly(poly2)} \n=> poly1 and poly2 overlap? ${polygonsOverlap(poly1, poly2) ? "True" : "False"}\n`);
        console.log(`poly1 = ${Poly(poly1)}, \npoly3 = ${Poly(poly3)} \n=> poly1 and poly3 overlap? ${polygonsOverlap(poly1, poly3) ? "True" : "False"}\n`);
        console.log(`poly2 = ${Poly(poly2)}, \npoly3 = ${Poly(poly3)} \n=> poly2 and poly3 overlap? ${polygonsOverlap(poly2, poly3) ? "True" : "False"}\n`);
})();
