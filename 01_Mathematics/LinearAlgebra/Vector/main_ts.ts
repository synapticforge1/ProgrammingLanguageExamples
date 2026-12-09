const CACHE_SIZE: number | null = null;

function hypotenuse(leg: number, otherLeg: number): number {
    return Math.sqrt(Math.pow(leg, 2) + Math.pow(otherLeg, 2));
}

class Vector {
    slope: number;
    length: number;
    private _angle: number | null = null;
    private _x: number | null = null;
    private _y: number | null = null;

    constructor(slope: number, length: number) {
        this.slope = slope;
        this.length = length;
    }

    get angle(): number {
        if (this._angle === null) {
            this._angle = Math.atan(this.slope);
        }
        return this._angle;
    }

    get x(): number {
        if (this._x === null) {
            this._x = this.length * Math.sin(this.angle);
        }
        return this._x;
    }

    get y(): number {
        if (this._y === null) {
            this._y = this.length * Math.cos(this.angle);
        }
        return this._y;
    }

    add(other: Vector): Vector {
        const newX = this.x + other.x;
        const newY = this.y + other.y;
        const newLength = hypotenuse(newX, newY);
        const newSlope = newY / newX;
        return new Vector(newSlope, newLength);
    }

    negate(): Vector {
        return new Vector(this.slope, -this.length);
    }

    subtract(other: Vector): Vector {
        return this.add(other.negate());
    }

    multiply(scalar: number): Vector {
        return new Vector(this.slope, this.length * scalar);
    }

    divide(scalar: number): Vector {
        return this.multiply(1 / scalar);
    }

    toString(): string {
        return `Vector(slope: ${this.slope}, length: ${this.length})`;
    }
}

(function main() {
    const v1 = new Vector(1, 1);

    console.log("Pretty print:");
    console.log(v1.toString());
    console.log();

    console.log("Addition:");
    const v2 = v1.add(v1);
    console.log(v2.toString());
    console.log();

    console.log("Subtraction:");
    console.log(v2.subtract(v1).toString());
    console.log();

    console.log("Multiplication:");
    console.log(v1.multiply(2).toString());
    console.log();

    console.log("Division:");
    console.log(v2.divide(2).toString());
})()