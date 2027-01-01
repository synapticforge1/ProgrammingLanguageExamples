// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints the vector as "[0.0, -5.0, 5.0]" (a whole number gets ".0", like Python's list), to match main_py.py.
//@ts-ignore
import { add, subtract, Matrix, matrix, multiply, dot} from 'npm:mathjs@15.3.0';

function LinePlaneCollision(planeNormal: Matrix, planePoint: Matrix, rayDirection: Matrix, rayPoint: Matrix, epsilon: number = 1e-6): Matrix {
    const ndotu = dot(planeNormal, rayDirection);
    if (Math.abs(ndotu as number) < epsilon) {
        throw new Error("no intersection or line is within plane");
    }

    const w = subtract(rayPoint, planePoint);
    const si = -dot(planeNormal, w) / ndotu as number;
    const Psi = add(add(w, multiply(si, rayDirection)), planePoint);
    return Psi;
}

function fmt(x: number): string {
    const s = String(x === 0 ? 0 : x);
    return s.includes(".") || s.includes("e") ? s : s + ".0";
}

(function main() {
    // Define plane
    const planeNormal = matrix([0, 0, 1]);
    const planePoint = matrix([0, 0, 5]); // Any point on the plane

    // Define ray
    const rayDirection = matrix([0, -1, -1]);
    const rayPoint = matrix([0, 0, 10]); // Any point along the ray

    const Psi = LinePlaneCollision(planeNormal, planePoint, rayDirection, rayPoint);
    console.log("intersection at [" + (Psi.toArray() as number[]).map(fmt).join(", ") + "]");
})();
