// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

val dirs = arrayOf(
    intArrayOf(1, 0), intArrayOf(0, 1), intArrayOf(1, 1), intArrayOf(1, -1),
    intArrayOf(-1, 0), intArrayOf(0, -1), intArrayOf(-1, -1), intArrayOf(-1, 1)
)

const val nRows = 10
const val nCols = 10
const val gridSize = nRows * nCols
const val minWords = 25

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
var state = 12345

// Next pseudo-random integer in 0..n-1.
fun rnd(n: Int): Int {
    state = state * 1664525 + 1013904223
    return ((state.toLong() and 0xFFFFFFFFL) shr 8).toInt() % n
}

fun shuffle(a: MutableList<String>) {
    for (i in a.size - 1 downTo 1) {
        val j = rnd(i + 1)
        val t = a[i]; a[i] = a[j]; a[j] = t
    }
}

class Grid {
    var numAttempts = 0
    val cells = Array(nRows) { CharArray(nCols) { ' ' } }
    val solutions = mutableListOf<String>()
}

fun readWords(fileName: String): MutableList<String> {
    val maxLen = maxOf(nRows, nCols)
    val rx = Regex("^[a-z]{3,$maxLen}$")
    return File(fileName).readLines()
        .map { it.trim().lowercase() }
        .filter { rx.matches(it) }
        .toMutableList()
}

fun createWordSearch(words: MutableList<String>): Grid? {
    var grid: Grid? = null
    var numAttempts = 0

    outer@ while (++numAttempts <= 100) {
        shuffle(words)

        grid = Grid()
        val messageLen = placeMessage(grid, "Rosetta Code")
        val target = gridSize - messageLen

        var cellsFilled = 0
        for (word in words) {
            cellsFilled += tryPlaceWord(grid, word)
            if (cellsFilled == target) {
                if (grid.solutions.size >= minWords) {
                    grid.numAttempts = numAttempts
                    break@outer
                } else break // grid is full but we didn't pack enough words, start over
            }
        }
    }
    return grid
}

fun placeMessage(grid: Grid, msg: String): Int {
    val clean = msg.uppercase().replace(Regex("[^A-Z]"), "")
    val messageLen = clean.length
    if (messageLen in 1 until gridSize) {
        val gapSize = gridSize / messageLen
        for (i in 0 until messageLen) {
            val pos = i * gapSize + rnd(gapSize + 1)
            grid.cells[pos / nCols][pos % nCols] = clean[i]
        }
        return messageLen
    }
    return 0
}

fun tryPlaceWord(grid: Grid, word: String): Int {
    val randDir = rnd(dirs.size)
    val randPos = rnd(gridSize)

    for (d in dirs.indices) {
        val dir = (d + randDir) % dirs.size
        for (p in 0 until gridSize) {
            val pos = (p + randPos) % gridSize
            val lettersPlaced = tryLocation(grid, word, dir, pos)
            if (lettersPlaced > 0) return lettersPlaced
        }
    }
    return 0
}

fun tryLocation(grid: Grid, word: String, dir: Int, pos: Int): Int {
    val r = pos / nCols
    val c = pos % nCols
    val len = word.length

    // check bounds
    if ((dirs[dir][0] == 1 && len + c > nCols) || (dirs[dir][0] == -1 && len - 1 > c) ||
        (dirs[dir][1] == 1 && len + r > nRows) || (dirs[dir][1] == -1 && len - 1 > r)
    ) return 0

    var rr = r
    var cc = c
    var overlaps = 0

    // check cells
    for (i in 0 until len) {
        if (grid.cells[rr][cc] != ' ' && grid.cells[rr][cc] != word[i]) return 0
        cc += dirs[dir][0]
        rr += dirs[dir][1]
    }

    rr = r
    cc = c
    // place
    for (i in 0 until len) {
        if (grid.cells[rr][cc] == word[i]) overlaps++ else grid.cells[rr][cc] = word[i]
        if (i < len - 1) {
            cc += dirs[dir][0]
            rr += dirs[dir][1]
        }
    }

    val lettersPlaced = len - overlaps
    if (lettersPlaced > 0) {
        grid.solutions.add(String.format("%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr))
    }
    return lettersPlaced
}

fun printResult(grid: Grid?) {
    if (grid == null || grid.numAttempts == 0) {
        println("No grid to display")
        return
    }
    val size = grid.solutions.size

    println("Attempts: ${grid.numAttempts}")
    println("Number of words: $size")

    println("\n     0  1  2  3  4  5  6  7  8  9\n")
    for (r in 0 until nRows) {
        print("$r   ")
        for (c in 0 until nCols) print(" ${grid.cells[r][c]} ")
        println()
    }
    println()

    for (i in 0 until size - 1 step 2) {
        println("${grid.solutions[i]}   ${grid.solutions[i + 1]}")
    }
    if (size % 2 == 1) println(grid.solutions[size - 1])
}

fun main() {
    printResult(createWordSearch(readWords("rsc/unixdict.txt")))
}
