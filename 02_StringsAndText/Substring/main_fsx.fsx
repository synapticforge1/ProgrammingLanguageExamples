// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let s = "abcdefgh"
let n, m = 2, 3
// starting from n=2 characters in and m=3 in length;
printfn "%s" (s.Substring(n - 1, m))
// starting from n characters in, up to the end of the string;
printfn "%s" (s.Substring(n - 1))
// whole string minus last character;
printfn "%s" (s.Substring(0, s.Length - 1))
// starting from a known character 'd' within the string and of m length;
let indx = s.IndexOf('d')
printfn "%s" (s.Substring(indx, m))
// starting from a known substring "cd" within the string and of m length.
let indx2 = s.IndexOf("cd")
printfn "%s" (s.Substring(indx2, m))
