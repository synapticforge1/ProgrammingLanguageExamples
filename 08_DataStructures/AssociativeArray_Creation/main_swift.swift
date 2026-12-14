// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Triple {
    let gold: Int
    let silver: Int
    let bronze: Int
}

// make an empty map
var olympicMedals = [String: Triple]()

// set values
olympicMedals["United States"] = Triple(gold: 1072, silver: 859, bronze: 749)
olympicMedals["Soviet Union"] = Triple(gold: 473, silver: 376, bronze: 355)
olympicMedals["Great Britain"] = Triple(gold: 246, silver: 276, bronze: 284)
olympicMedals["Germany"] = Triple(gold: 252, silver: 260, bronze: 270)

// Swift dictionaries are unordered, so print in the insertion order.
let order = ["United States", "Soviet Union", "Great Britain", "Germany"]
for country in order {
    if let t = olympicMedals[country] {
        print("\(country): Triple(gold=\(t.gold), silver=\(t.silver), bronze=\(t.bronze))")
    }
}
