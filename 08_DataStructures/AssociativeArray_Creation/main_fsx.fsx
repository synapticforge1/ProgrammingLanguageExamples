// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
open System
open System.Collections.Generic

type Triple = { Gold: int; Silver: int; Bronze: int }

// a Dictionary, as on the task page
let olympicMedals = Dictionary<string, Triple>()
olympicMedals.Add("United States", { Gold = 1072; Silver = 859; Bronze = 749 })
olympicMedals.Add("Soviet Union", { Gold = 473; Silver = 376; Bronze = 355 })
olympicMedals.["Great Britain"] <- { Gold = 246; Silver = 276; Bronze = 284 }
olympicMedals.["Germany"] <- { Gold = 252; Silver = 260; Bronze = 270 }

// a Dictionary keeps insertion order while nothing is removed
for KeyValue(country, t) in olympicMedals do
    printfn "%s: Triple(gold=%d, silver=%d, bronze=%d)" country t.Gold t.Silver t.Bronze
