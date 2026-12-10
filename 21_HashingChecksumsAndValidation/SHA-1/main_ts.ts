// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Written for this collection from the task description (Rosetta Code has no TypeScript solution; uses Web Crypto). Task text: GFDL 1.3. See ATTRIBUTION.md.
const data = new TextEncoder().encode("Ars longa, vita brevis");
const digest = new Uint8Array(await crypto.subtle.digest("SHA-1", data));
console.log(Array.from(digest, (b) => b.toString(16).padStart(2, "0")).join(""));
