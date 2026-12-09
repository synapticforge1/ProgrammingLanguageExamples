// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
let data: [[Int]] = [
    [4821, 7305, 1962], [9140, 2577, 6038], [3316, 8891, 5724],
    [7059, 1483, 9276], [2648, 6512, 3897],
]

func tag(_ name: String, _ txt: String, _ attr: String = "") -> String {
    return "<\(name)\(attr)>\(txt)</\(name)>"
}

let header = tag("tr", ",X,Y,Z".split(separator: ",", omittingEmptySubsequences: false).map { tag("th", String($0)) }.joined()) + "\n"
let rows = (1...5).map { i in
    tag("tr", tag("td", String(i), " style=\"font-weight: bold;\"") + data[i - 1].map { tag("td", String($0)) }.joined())
}.joined(separator: "\n")
print(tag("table", "\n" + header + rows + "\n"))
