#! deno run
function print(...angles: number[]): void {
        const names = ["Degrees", "Gradians", "Mils", "Radians"];
        const rnd = (a: number): number => Math.round(a * 10000) / 10000;
        const normal = [normalizeDeg, normalizeGrad, normalizeMil, normalizeRad];
        const convert: ((a: number) => number)[][] = [
            [a => a, degToGrad, degToMil, degToRad],
            [gradToDeg, a => a, gradToMil, gradToRad],
            [milToDeg, milToGrad, a => a, milToRad],
            [radToDeg, radToGrad, radToMil, a => a]
        ];
    
        console.log(`Angle            Normalized       Unit            Degrees         Gradians         Mils            Radians         `);
        for (const angle of angles) {
            for (let i = 0; i < 4; i++) {
                const nAngle = normal[i](angle);
                console.log(`${rnd(angle).toFixed(4).padEnd(16)}${rnd(nAngle).toFixed(4).padEnd(16)}${names[i].padEnd(16)}${rnd(convert[i][0](nAngle)).toFixed(4).padEnd(16)}${rnd(convert[i][1](nAngle)).toFixed(4).padEnd(16)}${rnd(convert[i][2](nAngle)).toFixed(4).padEnd(16)}${rnd(convert[i][3](nAngle)).toFixed(4).padEnd(16)}`);
            }
        }
    }
    
    function normalizeDeg(angle: number): number { return normalize(angle, 360); }
    function normalizeGrad(angle: number): number { return normalize(angle, 400); }
    function normalizeMil(angle: number): number { return normalize(angle, 6400); }
    function normalizeRad(angle: number): number { return normalize(angle, 2 * Math.PI); }
    function normalize(angle: number, N: number): number {
        while (angle <= -N) angle += N;
        while (angle >= N) angle -= N;
        return angle;
    }
    
    function degToGrad(angle: number): number { return angle * 10 / 9; }
    function degToMil(angle: number): number { return angle * 160 / 9; }
    function degToRad(angle: number): number { return angle * Math.PI / 180; }
    function gradToDeg(angle: number): number { return angle * 9 / 10; }
    function gradToMil(angle: number): number { return angle * 16; }
    function gradToRad(angle: number): number { return angle * Math.PI / 200; }
    function milToDeg(angle: number): number { return angle * 9 / 160; }
    function milToGrad(angle: number): number { return angle / 16; }
    function milToRad(angle: number): number { return angle * Math.PI / 3200; }
    function radToDeg(angle: number): number { return angle * 180 / Math.PI; }
    function radToGrad(angle: number): number { return angle * 200 / Math.PI; }
    function radToMil(angle: number): number { return angle * 3200 / Math.PI; }
    
    // Example usage:
    print(-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 6399, 1_000_000);
    
    
    