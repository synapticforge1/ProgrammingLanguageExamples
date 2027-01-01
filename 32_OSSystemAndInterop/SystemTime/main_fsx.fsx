// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
open System

let now = DateTime.UtcNow
eprintfn "%s" (now.ToString("yyyy-MM-dd HH:mm:ss 'UTC'", Globalization.CultureInfo.InvariantCulture))
printfn "System time read: year >= 2025: %s" (if now.Year >= 2025 then "true" else "false")
