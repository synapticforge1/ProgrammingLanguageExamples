// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
var now = DateTime.Now;
Console.Error.WriteLine(now);
Console.WriteLine($"System time read: year >= 2025: {(now.Year >= 2025 ? "true" : "false")}");
