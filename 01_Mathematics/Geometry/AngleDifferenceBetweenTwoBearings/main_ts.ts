function center(s: string, w: number, fill: string): string {
    const left = Math.floor((w - s.length) / 2);
    const right = w - s.length - left;
    return fill.repeat(left) + s + fill.repeat(right);
}

function deltaBearing(b1: number, b2: number): number {
    const diff = b2 - b1;
    const mod = 180;
    return ((diff % mod) + mod) % mod;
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