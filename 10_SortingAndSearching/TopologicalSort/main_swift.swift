// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func makeLibs(_ dw01Extra: [String]) -> [(String, [String])] {
  return [
  ("des_system_lib", ["std", "synopsys", "std_cell_lib", "des_system_lib", "dw02", "dw01", "ramlib", "ieee"]),
  ("dw01", ["ieee", "dw01", "dware", "gtech"] + dw01Extra),
  ("dw02", ["ieee", "dw02", "dware"]),
  ("dw03", ["std", "synopsys", "dware", "dw03", "dw02", "dw01", "ieee", "gtech"]),
  ("dw04", ["dw04", "ieee", "dw01", "dware", "gtech"]),
  ("dw05", ["dw05", "ieee", "dware"]),
  ("dw06", ["dw06", "ieee", "dware"]),
  ("dw07", ["ieee", "dware"]),
  ("dware", ["ieee", "dware"]),
  ("gtech", ["ieee", "gtech"]),
  ("ramlib", ["std", "ieee"]),
  ("std_cell_lib", ["ieee", "std_cell_lib"]),
  ("synopsys", [])
  ]
}

struct Library {
  var name: String
  var children: [String]
  var numParents: Int
}

func buildLibraries(_ input: [(String, [String])]) -> [String: Library] {
  var libraries = [String: Library]()

  for (name, parents) in input {
    var numParents = 0

    for parent in parents where parent != name {
      numParents += 1

      libraries[parent, default: Library(name: parent, children: [], numParents: 0)].children.append(name)
    }

    libraries[name, default: Library(name: name, children: [], numParents: numParents)].numParents = numParents
  }

  return libraries
}

func topologicalSort(libs: [String: Library]) -> [String]? {
  var libs = libs
  var needsProcessing = Set(libs.keys)
  var options = libs.compactMap({ $0.value.numParents == 0 ? $0.key : nil })
  var sorted = [String]()

  while let cur = options.popLast() {
    for children in libs[cur]?.children ?? [] {
      libs[children]?.numParents -= 1

      if libs[children]?.numParents == 0 {
        options.append(libs[children]!.name)
      }
    }

    libs[cur]?.children.removeAll()

    sorted.append(cur)
    needsProcessing.remove(cur)
  }

  guard needsProcessing.isEmpty else {
    return nil
  }

  return sorted
}

print("Compile order, one dependency level per line:")
let built = buildLibraries(makeLibs([]))
let order = topologicalSort(libs: built)!
// the order is topological and children lists the libraries that depend on a library,
// so a library's level is one more than the deepest library it depends on.
var level = [String: Int]()
for n in order {
  level[n] = max(level[n] ?? 1, 1)
  for c in built[n]!.children { level[c] = max(level[c] ?? 1, level[n]! + 1) }
}
var byLevel = [Int: [String]]()
for n in order { byLevel[level[n]!, default: []].append(n) }
for l in byLevel.keys.sorted() {
  let names = byLevel[l]!.sorted { Array($0.utf8).lexicographicallyPrecedes(Array($1.utf8)) }
  print("\(l): \(names.joined(separator: " "))")
}
print("\nWith dw04 added to the dependencies of dw01:")
print(topologicalSort(libs: buildLibraries(makeLibs(["dw04"]))) != nil ? "orderable" : "unorderable: dependency cycle detected")
