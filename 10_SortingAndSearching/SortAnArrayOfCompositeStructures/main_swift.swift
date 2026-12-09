// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
extension Sequence {
  func sorted<Value>(
    on: KeyPath<Element, Value>,
    using: (Value, Value) -> Bool
  ) -> [Element] where Value: Comparable {
    return withoutActuallyEscaping(using, do: {using -> [Element] in
      return self.sorted(by: { using($0[keyPath: on], $1[keyPath: on]) })
    })
  }
}

struct Person {
  var name: String
  var role: String
}

let people = [
  Person(name: "David", role: "Manager"), Person(name: "Alice", role: "Sales"),
  Person(name: "Joanna", role: "Director"), Person(name: "Henry", role: "Admin"),
  Person(name: "Tim", role: "Sales"), Person(name: "Juan", role: "Admin"),
]

for p in people.sorted(on: \.name, using: <) {
  let pad = String(repeating: " ", count: max(0, 6 - p.name.count))
  print("\(p.name)\(pad) : \(p.role)")
}
