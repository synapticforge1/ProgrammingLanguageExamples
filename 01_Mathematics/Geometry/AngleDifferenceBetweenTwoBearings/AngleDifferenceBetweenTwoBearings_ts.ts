#!deno run
function deltaBearing(b1: number, b2: number): number {
        return ((b2 - b1 + 540) % 360) - 180;
    }
    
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
    
    console.log(`.${'-'.repeat(7)} b1 ${'-'.repeat(7)}.${'-'.repeat(7)} b2 ${'-'.repeat(7)}.${'-'.repeat(3)} db ${'-'.repeat(3)}.`);
    dataSet.forEach(d => {
        console.log(`|${d[0].toString().padStart(19)}|${d[1].toString().padStart(19)}|${deltaBearing(d[0], d[1]).toFixed(4).padStart(9)}|`);
    });
    
    
    