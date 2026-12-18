// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

Console.OutputEncoding <- Text.UTF8Encoding(false)

// GetTempFileName creates a uniquely named, zero-byte file and returns its path
let path = Path.GetTempFileName()
printfn "Temporary file created exclusively - Exists: %s" ((File.Exists path).ToString().ToLower())
File.WriteAllText(path, "Hello, temporary file")
printfn "Wrote and read back: %s" (File.ReadAllText path)
File.Delete path
printfn "Cleanup Check - Exists: %s" ((File.Exists path).ToString().ToLower())
