// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
using System;
using System.IO;

// GetTempFileName creates a uniquely named, zero-byte file and returns its path
string path = Path.GetTempFileName();
Console.WriteLine($"Temporary file created exclusively - Exists: {File.Exists(path).ToString().ToLower()}");
File.WriteAllText(path, "Hello, temporary file");
Console.WriteLine($"Wrote and read back: {File.ReadAllText(path)}");
File.Delete(path);
Console.WriteLine($"Cleanup Check - Exists: {File.Exists(path).ToString().ToLower()}");
