// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Point<'T> = { x: 'T; y: 'T }

let p = { x = 1.0; y = 2.5 }
printfn "x=%.1f, y=%.1f" p.x p.y
