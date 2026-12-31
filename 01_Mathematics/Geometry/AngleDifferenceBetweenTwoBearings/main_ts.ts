// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): deltaBearing wrapped the difference into 0 to 180, which does not give the task's -180 to +180 result; it now follows main_py.py (fmod by 360, then fold into -180 <= r < 180).
function center(s: string, w: number, fill: string): string {
    const left = Math.floor((w - s.length) / 2);
    const right = w - s.length - left;
    return fill.repeat(left) + s + fill.repeat(right);
}

function deltaBearing(b1: number, b2: number): number {
    const r = (b2 - b1) % 360;
    if (r < -180) return r + 360;
    if (r >= 180) return r - 360;
    return r;
}

 (function main() {
    const dataSet: [number, number][] = [
        [20, 45],
        [-45, 45],
        [-85, 90],
        [-95, 90],
        [-45, 125],
        [-45, 145],
        [29.4803, -88.6381],
        [-78.3251, -159.036],
        [-70099.74233810938, 29840.67437876723],
        [-165313.6666297357, 33693.9894517456],
        [1174.8380510598456, -154146.66490124757],
        [60175.77306795546, 42213.07192354373]
    ];

    console.log(`.${center(' b1 ', 20, '-')}.${center(' b2 ', 20, '-')}.${center(' db ', 20, '-')}.`);

    for (const d of dataSet) {
        console.log(`| ${d[0].toFixed(11).padStart(19, ' ')}| ${d[1].toFixed(11).padStart(19, ' ')}| ${deltaBearing(d[0], d[1]).toFixed(11).padStart(19, ' ')}|`);
    }
})();