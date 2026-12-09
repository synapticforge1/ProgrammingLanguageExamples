// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (indexOf is now firstIndex(of:)). See ATTRIBUTION.md.
let haystack = ["Zig","Zag","Wally","Ronald","Bush","Krusty","Charlie","Bush","Bozo"]
for needle in ["Washington","Bush"] {
  if let index = haystack.firstIndex(of: needle) {
    print("\(index) \(needle)")
  } else {
    print("\(needle) is not in haystack")
  }
}
