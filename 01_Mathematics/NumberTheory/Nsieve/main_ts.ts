// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import process from "node:process";

function nsieve(n: number): void {
  let count = 0;
  const flags = new Uint8Array(n);
  
  for (let i = 2; i < n; i++) {
    if (flags[i] === 0) {
      count++;
      for (let j = i << 1; j < n; j += i) {
        flags[j] = 1;
      }
    }
  }
  
  console.log(`Primes up to ${n.toString().padStart(8)} ${count.toString().padStart(8)}`);
}

const n = process.argv[2] ? Number(process.argv[2]) : 4;
  
for (let i = 0; i < 3; i++) {
  nsieve(10000 << (n - i));
}

