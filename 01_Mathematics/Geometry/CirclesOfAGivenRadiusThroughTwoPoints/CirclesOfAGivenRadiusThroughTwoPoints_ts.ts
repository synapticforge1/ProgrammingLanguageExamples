#! bun run --bun
type Pt = { x: number, y: number };
type Circle = { x: number, y: number, r: number };

function circlesFromP1P2R(p1: Pt, p2: Pt, r: number): [Circle, Circle] {
    if (r === 0.0) {
        throw new Error('radius of zero');
    }
    const { x: x1, y: y1 } = p1;
    const { x: x2, y: y2 } = p2;
    if (p1 === p2) {
        throw new Error('coincident points gives infinite number of Circles');
    }

    const dx = x2 - x1;
    const dy = y2 - y1;

    const q = Math.sqrt(dx ** 2 + dy ** 2);
    if (q > 2.0 * r) {
        throw new Error('separation of points > diameter');
    }

    const x3 = (x1 + x2) / 2;
    const y3 = (y1 + y2) / 2;

    const d = Math.sqrt(r ** 2 - (q / 2) ** 2);

    const c1: Circle = {
        x: x3 - d * dy / q,
        y: y3 + d * dx / q,
        r: Math.abs(r)
    };

    const c2: Circle = {
        x: x3 + d * dy / q,
        y: y3 - d * dx / q,
        r: Math.abs(r)
    };

    return [c1, c2];
}

// Example usage:
const pointsAndRadius = [
    { p1: { x: 0.1234, y: 0.9876 }, p2: { x: 0.8765, y: 0.2345 }, r: 2.0 },
    { p1: { x: 0.0000, y: 2.0000 }, p2: { x: 0.0000, y: 0.0000 }, r: 1.0 },
    { p1: { x: 0.1234, y: 0.9876 }, p2: { x: 0.1234, y: 0.9876 }, r: 2.0 },
    { p1: { x: 0.1234, y: 0.9876 }, p2: { x: 0.8765, y: 0.2345 }, r: 0.5 },
    { p1: { x: 0.1234, y: 0.9876 }, p2: { x: 0.1234, y: 0.9876 }, r: 0.0 },
    // Add more test cases as needed
];

for (const { p1, p2, r } of pointsAndRadius) {
    console.log(`Through points:\n  ${JSON.stringify(p1)},\n  ${JSON.stringify(p2)}\n  and radius ${r}\nYou can construct the following circles:`);
    try {
        const [circle1, circle2] = circlesFromP1P2R(p1, p2, r);
        console.log(`  ${JSON.stringify(circle1)}\n  ${JSON.stringify(circle2)}\n`);
    } catch (error) {
        console.error(`  ERROR: ${(error as Error).message}\n`);
    }
}