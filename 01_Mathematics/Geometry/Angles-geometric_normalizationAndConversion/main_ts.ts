// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): the task's twelfth angle 399 is added, and each value is printed the way Python prints round(x, 4) (rnd: toFixed(4) rounds the exact value, then the trailing zeros go, one digit stays after the point) instead of Math.round(a * 10000) / 10000, which drops the decimal point on whole numbers and rounds from the product x * 10000.
const PI = Math.PI;

function normalize(angle: number, n: number): number {
    while (angle <= -n) {
        angle += n;
    }
    while (angle >= n) {
        angle -= n;
    }
    return angle;
}

function normalizeDeg(angle: number): number { return normalize(angle, 360); }
function normalizeGrad(angle: number): number { return normalize(angle, 400); }
function normalizeMil(angle: number): number { return normalize(angle, 6400); }
function normalizeRad(angle: number): number { return normalize(angle, 2 * PI); }

function degToGrad(angle: number): number { return angle * 10 / 9; }
function degToMil(angle: number): number { return angle * 160 / 9; }
function degToRad(angle: number): number { return angle * PI / 180; }

function gradToDeg(angle: number): number { return angle * 9 / 10; }
function gradToMil(angle: number): number { return angle * 16; }
function gradToRad(angle: number): number { return angle * PI / 200; }

function milToDeg(angle: number): number { return angle * 9 / 160; }
function milToGrad(angle: number): number { return angle / 16; }
function milToRad(angle: number): number { return angle * PI / 3200; }

function radToDeg(angle: number): number { return angle * 180 / PI; }
function radToGrad(angle: number): number { return angle * 200 / PI; }
function radToMil(angle: number): number { return angle * 3200 / PI; }

function identity(angle: number): number { return angle; }

function printAngles(...angles: number[]): void {
    const rnd = (a: number) => {
        const t = a.toFixed(4).replace(/0+$/, "");
        return t.endsWith(".") ? t + "0" : t;
    };
    const names = ["Degrees", "Gradians", "Mils", "Radians"];
    const normal = [normalizeDeg, normalizeGrad, normalizeMil, normalizeRad];
    const convert: ((a: number) => number)[][] = [
        [identity, degToGrad, degToMil, degToRad],
        [gradToDeg, identity, gradToMil, gradToRad],
        [milToDeg, milToGrad, identity, milToRad],
        [radToDeg, radToGrad, radToMil, identity]
    ];

    console.log(`${'Angle'.padEnd(16)}${'Normalized'.padEnd(16)}${'Unit'.padEnd(16)}${'Degrees'.padEnd(16)}${'Gradians'.padEnd(16)}${'Mils'.padEnd(16)}${'Radians'.padEnd(16)}`);

    angles.forEach(angle => {
        for (let i = 0; i < 4; i++) {
            const nAngle = normal[i](angle);
            console.log(`${rnd(angle).padEnd(16)}${rnd(nAngle).padEnd(16)}${names[i].padEnd(16)}${rnd(convert[i][0](nAngle)).padEnd(16)}${rnd(convert[i][1](nAngle)).padEnd(16)}${rnd(convert[i][2](nAngle)).padEnd(16)}${rnd(convert[i][3](nAngle)).padEnd(16)}`);
        }
    });
}

(function main() {
    printAngles(-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000);
})();