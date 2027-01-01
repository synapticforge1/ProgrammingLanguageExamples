// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
const now = new Date();
console.error(now.toISOString().slice(0, 19).replace("T", " ") + " UTC");
console.log(`System time read: year >= 2025: ${now.getUTCFullYear() >= 2025}`);
