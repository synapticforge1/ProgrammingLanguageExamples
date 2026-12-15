// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
for s in [ "knights"; "socks"; "brooms" ] do
    printfn "['%s', '%s', '%s']" (s.Substring(1)) (s.Substring(0, s.Length - 1)) (s.Substring(1, s.Length - 2))
