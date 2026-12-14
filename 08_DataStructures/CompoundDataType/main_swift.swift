// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Structure
struct Point {
    var x: Double
    var y: Double
}

let p = Point(x: 1.0, y: 2.5)
print("x=\(p.x), y=\(p.y)")
