// Original example from this collection (not a Rosetta Code task): Beam moment
// Existing TypeScript version from this collection (written before the 18-language conversion).
// Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
function mom(w: number, l: number): number {
    return w * l * l / 8.0;
}

(function main() {
    for (const [w, l] of [[100.0, 10.0], [20.0, 6.0], [12.5, 4.0], [1.5, 0.5]]) {
        console.log(`w = ${w.toFixed(6)}, l = ${l.toFixed(6)}: moment = ${mom(w, l).toFixed(6)}`);
    }
})();
