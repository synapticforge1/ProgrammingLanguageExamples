// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift's sort has been stable in practice since Swift 5 but is not documented as such,
// so ties are broken explicitly by the original position.
let countryCity: [(String, String)] = [
    ("UK", "London"),
    ("US", "New York"),
    ("US", "Birmingham"),
    ("UK", "Birmingham"),
]

func stableSorted(_ rows: [(String, String)], by key: ((String, String)) -> String) -> [(String, String)] {
    let order = rows.indices.sorted { a, b in
        let ka = key(rows[a]), kb = key(rows[b])
        return ka == kb ? a < b : ka < kb
    }
    return order.map { rows[$0] }
}

func show(_ title: String, _ rows: [(String, String)]) {
    print(title)
    for r in rows { print("\(r.0) \(r.1)") }
}

show("Original:", countryCity)
print("")
show("When sorted by city:", stableSorted(countryCity) { $0.1 })
print("")
show("When sorted by country:", stableSorted(countryCity) { $0.0 })
