// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 and the shared test data. See ATTRIBUTION.md.
// Park-Miller "minstd" generator, the same in every language: state starts at 1.
nonisolated(unsafe) var state: Int = 1

func randrange(_ n: Int) -> Int {
  state = state * 48271 % 2147483647
  return state % n
}

func one_of_n(n: Int) -> Int {
  var result = 1
  for i in 2...n {
    if randrange(i) < 1 {
      result = i
    }
  }
  return result
}

var counts = [0,0,0,0,0,0,0,0,0,0]
for _ in 0..<1_000_000 {
  counts[one_of_n(n: 10)-1] += 1
}

print(counts)
