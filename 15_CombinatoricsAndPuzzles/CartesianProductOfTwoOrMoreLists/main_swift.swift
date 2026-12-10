// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func + <T>(el: T, arr: [T]) -> [T] {
  var ret = arr

  ret.insert(el, at: 0)

  return ret
}

func cartesianProduct<T>(_ arrays: [[T]]) -> [[T]] {
  guard let head = arrays.first else {
    return []
  }

  let first = Array(head)

  func pel(
    _ el: T,
    _ ll: [[T]],
    _ a: [[T]] = []
  ) -> [[T]] {
    switch ll.count {
    case 0:
      return a.reversed()
    case _:
      let tail = Array(ll.dropFirst())
      let head = ll.first!

      return pel(el, tail, el + head + a)
    }
  }

  return arrays.reversed()
    .reduce([first], {res, el in el.flatMap({ pel($0, res) }) })
    .map({ Array($0.dropLast(first.count)) })
}

func show(_ lists: [[Int]]) {
  print(lists.map { "\($0)" }.joined(separator: " x "))
  print(cartesianProduct(lists))
  print("")
}

show([[1, 2], [3, 4]])
show([[3, 4], [1, 2]])
show([[1, 2], []])
show([[], [1, 2]])
show([[1776, 1789], [7, 12], [4, 14, 23], [0, 1]])
show([[1, 2, 3], [30], [500, 100]])
show([[1, 2, 3], [], [500, 100]])
