// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let bar = Array("▁▂▃▄▅▆▇█")

func sparkline(_ numbers: [Double]) -> (Double, Double, String) {
    let mn = numbers.min()!, mx = numbers.max()!
    let extent = mx - mn
    var sp = ""
    for n in numbers {
        sp.append(bar[min(bar.count - 1, Int((n - mn) / extent * Double(bar.count)))])
    }
    return (mn, mx, sp)
}

for line in ["0 0 1 1", " 0 1 19 20", " 0 999 4000 4999 7000 7999",
             "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1", "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 "] {
    print("\nNumbers: " + line)
    let numbers = line.split(whereSeparator: { $0 == " " || $0 == "," }).map { Double($0)! }
    let (mn, mx, sp) = sparkline(numbers)
    print(String(format: "  min: %f; max: %f", mn, mx))
    print("  " + sp)
}
