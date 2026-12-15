// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
const now = new Date()
console.error(now) // => Sat, 28 May 2011 08:22:53 GMT
console.error(Date.now()) // => 1306571005417 // Unix epoch
console.log(`System time read: year >= 2025: ${now.getFullYear() >= 2025}`)
