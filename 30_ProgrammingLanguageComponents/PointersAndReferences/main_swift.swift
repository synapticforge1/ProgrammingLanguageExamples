// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Cell {
    var value: Int
    init(_ value: Int) { self.value = value }
}

// Swift arrays are values (assignment copies), so a class holds the array that the alias shares
final class Box {
    var items: [Int]
    init(_ items: [Int]) { self.items = items }
}

func foo(_ s: String) { print(s) }

func join(_ v: [Int]) -> String { v.map(String.init).joined(separator: " ") }

let d = Cell(10)
print(d.value)

let b: [(String) -> Void] = [foo] // a function reference in an array
b[0]("foo")

var v = 3
var other = 7
withUnsafeMutablePointer(to: &v) { pointer in
    print("var = \(pointer.pointee), *pointer = \(pointer.pointee)")
    pointer.pointee = 42
}
print("after *pointer = 42: var = \(v)")
withUnsafeMutablePointer(to: &other) { pointer in
    print("pointer rebound to other: *pointer = \(pointer.pointee)")
}

let array = [1, 2, 3, 7]
array.withUnsafeBufferPointer { p in
    print("element 4 through an array pointer: \((p.baseAddress! + 3).pointee)")
}

let x = Cell(0)
let alias = x
x.value = 5
print("alias of an object sees the change: \(alias.value)")

let arr = Box([1, 2, 3])
let same = arr
arr.items[0] = 99
let copy = arr.items
arr.items[1] = 77
print("arr = \(join(arr.items)), alias = \(join(same.items)), copy = \(join(copy))")

let pointer: UnsafeMutablePointer<Int>? = nil
print("pointer is null: \(pointer == nil)")
