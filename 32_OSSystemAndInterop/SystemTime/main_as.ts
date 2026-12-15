// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
const now = new Date(Date.now());
process.stderr.write(now.toISOString() + "\n");
console.log("System time read: year >= 2025: " + (now.getUTCFullYear() >= 2025 ? "true" : "false"));
