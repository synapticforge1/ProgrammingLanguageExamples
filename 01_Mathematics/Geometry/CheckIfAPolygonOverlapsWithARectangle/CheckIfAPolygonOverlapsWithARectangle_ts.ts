#! bun run --bun
type Vector2 = {
        x: number;
        y: number;
};
    
    type Projection = {
        min: number;
        max: number;
};
    
    type Rectangle = {
        x: number;
        y: number;
        w: number;
        h: number;
};
    
function dot(v1: Vector2, v2: Vector2): number {
        return v1.x * v2.x + v1.y * v2.y;
}
    
function getAxes(poly: number[][], axes: Vector2[]): void {
        let vector1: Vector2, vector2: Vector2, edge: Vector2;
        for (let i = 0; i < poly.length; ++i) {
            vector1 = { x: poly[i][0], y: poly[i][1] };
            let j = (i + 1 === poly.length) ? 0 : i + 1;
            vector2 = { x: poly[j][0], y: poly[j][1] };
            edge = { x: vector1.x - vector2.x, y: vector1.y - vector2.y };
            axes[i] = { x: -edge.y, y: edge.x };
        }
}
    
function projectOntoAxis(poly: number[][], axis: Vector2): Projection {
        let vector0: Vector2 = { x: poly[0][0], y: poly[0][1] };
        let min: number = dot(axis, vector0);
        let max: number = min;
        for (let i = 1; i < poly.length; ++i) {
            let vector: Vector2 = { x: poly[i][0], y: poly[i][1] };
            let p: number = dot(axis, vector);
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
    
function rectToPolygon(r: Rectangle, poly: number[][]): void {
        poly[0] = [r.x, r.y];
        poly[1] = [r.x, r.y + r.h];
        poly[2] = [r.x + r.w, r.y + r.h];
        poly[3] = [r.x + r.w, r.y];
}
    
function polygonOverlapsRect(poly1: number[][], rect: Rectangle): boolean {
        const len2: number = 4;
        let axes1: Vector2[] = new Array(poly1.length);
        let axes2: Vector2[] = new Array(len2);
        let proj1: Projection, proj2: Projection;
        let poly2: number[][] = new Array(len2).fill([]).map(() => new Array(2));
        rectToPolygon(rect, poly2);
        getAxes(poly1, axes1);
        getAxes(poly2, axes2);
        for (let axis of axes1) {
            proj1 = projectOntoAxis(poly1, axis);
            proj2 = projectOntoAxis(poly2, axis);
            if (!projectionsOverlap(proj1, proj2)) return false;
        }
        for (let axis of axes2) {
            proj1 = projectOntoAxis(poly1, axis);
            proj2 = projectOntoAxis(poly2, axis);
            if (!projectionsOverlap(proj1, proj2)) return false;
        }
        return true;
}
    
function printPoly(poly: number[][]): void {
        console.log("{ ", poly.map(vertex => `{${vertex.join(", ")}}`).join(", "), " }");
}
    
function main(): void {
        let poly: number[][] = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]];
        let poly2: number[][] = new Array(4).fill([]).map(() => new Array(2));
        let rect1: Rectangle = { x: 4, y: 0, w: 2, h: 2 };
        let rect2: Rectangle = { x: 1, y: 0, w: 8, h: 2 };
        console.log("poly  = ");
        printPoly(poly);
        console.log(`rect1 = {${rect1.x}, ${rect1.y}, ${rect1.w}, ${rect1.h}} => `);
        rectToPolygon(rect1, poly2);
        printPoly(poly2);
        console.log(`rect2 = {${rect2.x}, ${rect2.y}, ${rect2.w}, ${rect2.h}} => `);
        rectToPolygon(rect2, poly2);
        printPoly(poly2);
        console.log();
        console.log(`poly and rect1 overlap? ${polygonOverlapsRect(poly, rect1)}`);
        console.log(`poly and rect2 overlap? ${polygonOverlapsRect(poly, rect2)}`);
}
    
main();    