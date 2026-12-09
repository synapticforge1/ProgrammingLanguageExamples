#! bun run --bun
type Vector2 = {
        x: number;
        y: number;
};
    
type Projection = {
        min: number;
        max: number;
};
    
function dot(v1: Vector2, v2: Vector2): number {
        return v1.x * v2.x + v1.y * v2.y;
}
    
function getAxes(poly: number[][], axes: Vector2[]): void {
        for (let i = 0; i < poly.length; ++i) {
            const vector1: Vector2 = { x: poly[i][0], y: poly[i][1] };
            const j = (i + 1 === poly.length) ? 0 : i + 1;
            const vector2: Vector2 = { x: poly[j][0], y: poly[j][1] };
            const edge: Vector2 = { x: vector1.x - vector2.x, y: vector1.y - vector2.y };
            axes[i] = { x: -edge.y, y: edge.x };
        }
}
    
function projectOntoAxis(poly: number[][], axis: Vector2): Projection {
        let vector: Vector2 = { x: poly[0][0], y: poly[0][1] };
        let min: number = dot(axis, vector);
        let max: number = min;
        for (let i = 1; i < poly.length; ++i) {
            vector = { x: poly[i][0], y: poly[i][1] };
            const p: number = dot(axis, vector);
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
    
function polygonsOverlap(poly1: number[][], poly2: number[][], len1: number, len2: number): boolean {
        const axes1: Vector2[] = new Array(len1);
        const axes2: Vector2[] = new Array(len2);
        getAxes(poly1, axes1);
        getAxes(poly2, axes2);
        for (let axis of axes1) {
            const proj1 = projectOntoAxis(poly1, axis);
            const proj2 = projectOntoAxis(poly2, axis);
            if (!projectionsOverlap(proj1, proj2)) return false;
        }
        for (let axis of axes2) {
            const proj1 = projectOntoAxis(poly1, axis);
            const proj2 = projectOntoAxis(poly2, axis);
            if (!projectionsOverlap(proj1, proj2)) return false;
        }
        return true;
}
    
function printPoly(poly: number[][]): void {
        console.log("{ ");
        for (let i = 0; i < poly.length; ++i) {
            console.log("{");
            for (let j = 0; j < 2; ++j) {
                console.log(poly[i][j]);
                if (j === 0) console.log(", ");
            }
            console.log("}");
            if (i < poly.length - 1) console.log(", ");
        }
        console.log(" }");
}
    
function main(): void {
        const poly1: number[][] = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]];
        const poly2: number[][] = [[4, 0], [4, 2], [5, 4], [6, 2], [6, 0]];
        const poly3: number[][] = [[1, 0], [1, 2], [5, 4], [9, 2], [9, 0]];
        console.log("poly1 = ");
        printPoly(poly1);
        console.log("poly2 = ");
        printPoly(poly2);
        console.log("poly3 = ");
        printPoly(poly3);
        console.log("\n");
        console.log(`poly1 and poly2 overlap? ${polygonsOverlap(poly1, poly2, 5, 5)}`);
        console.log(`poly1 and poly3 overlap? ${polygonsOverlap(poly1, poly3, 5, 5)}`);
        console.log(`poly2 and poly3 overlap? ${polygonsOverlap(poly2, poly3, 5, 5)}`);
}
    
main();    