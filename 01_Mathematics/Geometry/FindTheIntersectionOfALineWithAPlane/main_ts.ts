//@ts-ignore
import { add, subtract, Matrix, matrix, multiply, dot} from 'npm:mathjs';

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

(function main() {
    // Define plane
    const planeNormal = matrix([0, 0, 1]);
    const planePoint = matrix([0, 0, 5]); // Any point on the plane

    // Define ray
    const rayDirection = matrix([0, -1, -1]);
    const rayPoint = matrix([0, 0, 10]); // Any point along the ray

    const Psi = LinePlaneCollision(planeNormal, planePoint, rayDirection, rayPoint);
    console.log("intersection at", Psi.toString());
})();