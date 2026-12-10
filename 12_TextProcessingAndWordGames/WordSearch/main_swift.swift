// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let dirs: [[Int]] = [[1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]]
let nRows = 10
let nCols = 10
let gridSize = nRows * nCols
let minWords = 25

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
var state: UInt32 = 12345

// Next pseudo-random integer in 0..n-1.
func rnd(_ n: Int) -> Int {
    state = state &* 1664525 &+ 1013904223
    return Int((state >> 8) % UInt32(n))
}

func shuffle(_ a: inout [[UInt8]]) {
    var i = a.count - 1
    while i > 0 {
        let j = rnd(i + 1)
        a.swapAt(i, j)
        i -= 1
    }
}

final class Grid {
    var numAttempts = 0
    var cells = [UInt8](repeating: 32, count: gridSize)
    var solutions: [String] = []
}

func readWords(_ filename: String) -> [[UInt8]] {
    guard let data = FileManager.default.contents(atPath: filename) else {
        FileHandle.standardError.write("cannot read \(filename)\n".data(using: .utf8)!)
        exit(1)
    }
    var words: [[UInt8]] = []
    for line in data.split(separator: 10, omittingEmptySubsequences: false) {
        var s = Array(line)
        while let l = s.last, l <= 32 { s.removeLast() }
        while let f = s.first, f <= 32 { s.removeFirst() }
        if s.count < 3 || s.count > nCols { continue }
        if s.allSatisfy({ $0 >= 97 && $0 <= 122 }) { words.append(s) }
    }
    return words
}

func placeMessage(_ grid: Grid, _ msg: String) -> Int {
    var clean: [UInt8] = []
    for ch in msg.uppercased().utf8 where ch >= 65 && ch <= 90 { clean.append(ch) }
    let messageLen = clean.count
    if messageLen > 0 && messageLen < gridSize {
        let gapSize = gridSize / messageLen
        for i in 0..<messageLen {
            let pos = i * gapSize + rnd(gapSize + 1)
            grid.cells[pos] = clean[i]
        }
        return messageLen
    }
    return 0
}

func tryLocation(_ grid: Grid, _ word: [UInt8], _ direction: Int, _ pos: Int) -> Int {
    let r = pos / nCols
    let c = pos % nCols
    let length = word.count
    let dc = dirs[direction][0]
    let dr = dirs[direction][1]

    // check bounds
    if (dc == 1 && (length + c) > nCols) || (dc == -1 && (length - 1) > c) ||
        (dr == 1 && (length + r) > nRows) || (dr == -1 && (length - 1) > r) {
        return 0
    }

    var rr = r
    var cc = c
    var overlaps = 0

    // check cells
    for i in 0..<length {
        let cell = grid.cells[rr * nCols + cc]
        if cell != 32 && cell != word[i] { return 0 }
        cc += dc
        rr += dr
    }

    rr = r
    cc = c
    // place
    for i in 0..<length {
        if grid.cells[rr * nCols + cc] == word[i] {
            overlaps += 1
        } else {
            grid.cells[rr * nCols + cc] = word[i]
        }
        if i < length - 1 {
            cc += dc
            rr += dr
        }
    }

    let lettersPlaced = length - overlaps
    if lettersPlaced > 0 {
        let w = String(decoding: word, as: UTF8.self)
        let pad = String(repeating: " ", count: max(0, 10 - length))
        grid.solutions.append("\(w)\(pad) (\(c),\(r))(\(cc),\(rr))")
    }
    return lettersPlaced
}

func tryPlaceWord(_ grid: Grid, _ word: [UInt8]) -> Int {
    let randDir = rnd(dirs.count)
    let randPos = rnd(gridSize)
    for d in 0..<dirs.count {
        let direction = (d + randDir) % dirs.count
        for p in 0..<gridSize {
            let pos = (p + randPos) % gridSize
            let lettersPlaced = tryLocation(grid, word, direction, pos)
            if lettersPlaced > 0 { return lettersPlaced }
        }
    }
    return 0
}

func createWordSearch(_ words: inout [[UInt8]]) -> Grid {
    var grid = Grid()
    var numAttempts = 0
    while numAttempts < 100 {
        numAttempts += 1
        shuffle(&words)
        grid = Grid()
        let messageLen = placeMessage(grid, "Rosetta Code")
        let target = gridSize - messageLen
        var cellsFilled = 0
        for word in words {
            cellsFilled += tryPlaceWord(grid, word)
            if cellsFilled == target {
                if grid.solutions.count >= minWords {
                    grid.numAttempts = numAttempts
                    return grid
                }
                break // grid is full but we didn't pack enough words, start over
            }
        }
    }
    return grid
}

func printResult(_ grid: Grid) {
    if grid.numAttempts == 0 {
        print("No grid to display")
        return
    }
    let size = grid.solutions.count
    print("Attempts: \(grid.numAttempts)")
    print("Number of words: \(size)")
    print("\n     0  1  2  3  4  5  6  7  8  9\n")
    for r in 0..<nRows {
        var line = "\(r)   "
        for c in 0..<nCols {
            line += " " + String(UnicodeScalar(grid.cells[r * nCols + c])) + " "
        }
        print(line)
    }
    print("")
    var i = 0
    while i + 1 < size {
        print("\(grid.solutions[i])   \(grid.solutions[i + 1])")
        i += 2
    }
    if size % 2 == 1 { print(grid.solutions[size - 1]) }
}

var words = readWords("rsc/unixdict.txt")
printResult(createWordSearch(&words))
