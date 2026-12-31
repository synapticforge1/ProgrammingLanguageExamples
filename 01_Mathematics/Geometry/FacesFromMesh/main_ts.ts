// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): each edge set prints sorted as {(1, 7), ...} and a perimeter is a list with spaces, like Python.
/**
 * Checks if two perimeters are equal by rotation or reflection.
 */
function perimEqual(p1: number[], p2: number[]): boolean {
    if (p1.length !== p2.length) return false;

    const set1 = new Set(p1);
    const set2 = new Set(p2);
    
    if (set1.size !== set2.size || ![...set1].every(x => set2.has(x))) {
        return false;
    }

    const len = p1.length;
    const checkRotations = (target: number[]): boolean => {
        for (let n = 0; n < len; n++) {
            const rotated = [...p1.slice(n), ...p1.slice(0, n)];
            if (rotated.every((val, index) => val === target[index])) {
                return true;
            }
        }
        return false;
    };

    if (checkRotations(p2)) return true;
    return checkRotations([...p2].reverse());
}

/**
 * Converts a collection of edges into an ordered perimeter sequence.
 */
function edgeToPeriphery(e: [number, number][]): number[] | string {
    // 1. Normalize edges (ensure smaller node is first) to match Python tuple set behavior
    // 2. Remove duplicates by converting to unique strings
    const uniqueNormalized = Array.from(
        new Set(e.map(pair => [...pair].sort((a, b) => a - b).join(',')))
    ).map(s => s.split(',').map(Number) as [number, number]);

    // 3. Sort lexicographically (matches Python's sorted() behavior on tuples)
    const edges = uniqueNormalized.sort((a, b) => a[0] - b[0] || a[1] - b[1]);

    if (edges.length === 0) return [];

    const first = edges.shift()!;
    let p: number[] = [first[0], first[1]];
    let last = p[p.length - 1];

    while (edges.length > 0) {
        let foundIndex = -1;
        for (let i = 0; i < edges.length; i++) {
            const [u, v] = edges[i];
            if (u === last || v === last) {
                foundIndex = i;
                const nextVal = u === last ? v : u;
                p.push(nextVal);
                last = nextVal;
                break;
            }
        }

        if (foundIndex !== -1) {
            edges.splice(foundIndex, 1);
        } else {
            return ">>>Error! Invalid edge format<<<";
        }
    }

    // Return all but the last element (p[:-1]) if it forms a closed loop
    return p.slice(0, -1);
}

// --- Test Suite ---

console.log('Perimeter format equality checks:');
const eqChecks = [
    { n1: 'Q', p1: [8, 1, 3], n2: 'R', p2: [1, 3, 8] },
    { n1: 'U', p1: [18, 8, 14, 10, 12, 17, 19], n2: 'V', p2: [8, 14, 10, 12, 17, 19, 18] }
];

eqChecks.forEach(({ n1, p1, n2, p2 }) => {
    console.log(`  ${n1} ${perimEqual(p1, p2) ? '==' : '!='} ${n2}`);
});

console.log('\nEdge to perimeter format translations:');
const edgeD: Record<string, [number, number][]> = {
    'E': [[1, 11], [7, 11], [1, 7]],
    'F': [[11, 23], [1, 17], [17, 23], [1, 11]],
    'G': [[8, 14], [17, 19], [10, 12], [10, 14], [12, 17], [8, 18], [18, 19]],
    'H': [[1, 3], [9, 11], [3, 11], [1, 11]]
};

for (const [name, edges] of Object.entries(edgeD)) {
    const result = edgeToPeriphery(edges);
    const shown = "{" + [...edges].sort((a, b) => a[0] - b[0] || a[1] - b[1]).map(([a, b]) => `(${a}, ${b})`).join(", ") + "}";
    const out = typeof result === "string" ? result : "[" + result.join(", ") + "]";
    console.log(`  ${name}: ${shown}\n     -> ${out}`);
}