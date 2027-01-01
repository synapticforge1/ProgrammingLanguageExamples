// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import process from "node:process";

function euler(f: (t: number, y: number) => number, y0: number, a: number, b: number, h: number): void {
  let t = a;
  let y = y0;
  while (t <= b) {
    process.stdout.write(`${t.toFixed(3).padStart(6)} ${y.toFixed(3).padStart(6)}\n`);
    t += h;
    y += h * f(t, y);
  }
}

function newtoncooling(_time: number, temp: number): number {
  return -0.07 * (temp - 20);
}

(function main() {
  euler(newtoncooling, 100, 0, 100, 10);
})();
