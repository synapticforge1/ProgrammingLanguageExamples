// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
const now = new Date();
console.error(now);
console.error(Date.now());
console.log(`System time read: year >= 2025: ${now.getFullYear() >= 2025}`);
