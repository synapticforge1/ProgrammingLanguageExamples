// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (MutableCollection/RandomAccessCollection requirements, sorted()/sort(), unsafe pointer API). See ATTRIBUTION.md.
struct DisjointSublistView<T> : MutableCollection, RandomAccessCollection {
  let array : UnsafeMutablePointer<T>
  let indexes : [Int]

  subscript (position: Int) -> T {
    get {
      return array[indexes[position]]
    }
    set {
      array[indexes[position]] = newValue
    }
  }
  var startIndex : Int { return 0 }
  var endIndex : Int { return indexes.count }
  func index(after i: Int) -> Int { return i + 1 }
  func index(before i: Int) -> Int { return i - 1 }
}

func sortDisjointSublist<T : Comparable>(_ array: inout [T], _ indexes: [Int]) {
  array.withUnsafeMutableBufferPointer { buf in
    var d = DisjointSublistView(array: buf.baseAddress!, indexes: indexes.sorted())
    d.sort()
  }
}

var a = [7, 6, 5, 4, 3, 2, 1, 0]
let ind = [6, 1, 7]
sortDisjointSublist(&a, ind)
print(a)
