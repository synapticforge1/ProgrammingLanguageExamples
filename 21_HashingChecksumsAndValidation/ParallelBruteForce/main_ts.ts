// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { createHash } from "node:crypto";
import { Buffer } from "node:buffer";

const h1 = Buffer.from("1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad", "hex");
const h2 = Buffer.from("3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b", "hex");
const h3 = Buffer.from("74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f", "hex");

function brute(firstLetterAscii: number): string[] {
  const found: string[] = [];
  const letters = Buffer.alloc(5);
  letters[0] = firstLetterAscii;

  for (let i = 97; i < 123; i++) {
    letters[1] = i;
    for (let j = 97; j < 123; j++) {
      letters[2] = j;
      for (let k = 97; k < 123; k++) {
        letters[3] = k;
        for (let l = 97; l < 123; l++) {
          letters[4] = l;
          
          const digest = createHash("sha256").update(letters).digest();

          if (
            digest.equals(h1) ||
            digest.equals(h2) ||
            digest.equals(h3)
          ) {
            const password = letters.toString("ascii");
            found.push(`${password} => ${digest.toString("hex")}`);
          }
        }
      }
    }
  }
  return found;
}

async function main() {
  const promises: Promise<string[]>[] = [];
  for (let i = 97; i < 123; i++) {
    promises.push(Promise.resolve().then(() => brute(i)));
  }
  const found = (await Promise.all(promises)).flat();
  // Print in the task's hash order, not in the order the passwords were found.
  for (const h of [h1, h2, h3]) {
    for (const line of found) {
      if (line.endsWith(" => " + h.toString("hex"))) console.log(line);
    }
  }
}

main();
