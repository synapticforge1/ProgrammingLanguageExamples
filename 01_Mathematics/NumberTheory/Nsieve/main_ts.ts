// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { parse } from "https://deno.land/std/flags/mod.ts";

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

// @ts-ignore
if (import.meta.main) {
  // @ts-ignore
  const args = parse(Deno.args);
  const n = args._[0] ? Number(args._[0]) : 4;
  
  for (let i = 0; i < 3; i++) {
    nsieve(10000 << (n - i));
  }
}

