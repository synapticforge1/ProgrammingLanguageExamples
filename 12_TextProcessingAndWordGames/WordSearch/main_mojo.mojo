# Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no regex library, so the word filter and the message filter are plain byte checks.

comptime N_ROWS = 10
comptime N_COLS = 10
comptime GRID_SIZE = 100
comptime MIN_WORDS = 25

def dir_x(d: Int) -> Int:
    if d == 0 or d == 2 or d == 3:
        return 1
    if d == 4 or d == 6 or d == 7:
        return -1
    return 0


def dir_y(d: Int) -> Int:
    if d == 1 or d == 2 or d == 7:
        return 1
    if d == 3 or d == 5 or d == 6:
        return -1
    return 0


struct Rng(Copyable, Movable):
    # Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
    var state: UInt64

    def __init__(out self):
        self.state = 12345

    def rnd(mut self, n: Int) -> Int:
        self.state = (self.state * 1664525 + 1013904223) & 0xFFFFFFFF
        return Int((self.state >> 8) % UInt64(n))


struct Grid(Copyable, Movable):
    var num_attempts: Int
    var cells: List[Int]  # byte code per cell, 0 = empty
    var solutions: List[String]

    def __init__(out self):
        self.num_attempts = 0
        self.cells = List[Int]()
        for _ in range(GRID_SIZE):
            self.cells.append(0)
        self.solutions = List[String]()


def shuffle(mut a: List[String], mut rng: Rng):
    var i = len(a) - 1
    while i > 0:
        var j = rng.rnd(i + 1)
        var t = a[i]
        a[i] = a[j]
        a[j] = t
        i -= 1


def read_words(filename: String) raises -> List[String]:
    var words = List[String]()
    var text: String
    with open(filename, "r") as f:
        text = f.read()
    for piece in text.split("\n"):
        var s = String(String(piece).strip()).lower()
        var n = s.byte_length()
        if n < 3 or n > 10:
            continue
        var ok = True
        for b in s.as_bytes():
            if b < 97 or b > 122:
                ok = False
                break
        if ok:
            words.append(s)
    return words^


def place_message(mut grid: Grid, msg: String, mut rng: Rng) -> Int:
    var m = List[Int]()
    for b in msg.upper().as_bytes():
        if b >= 65 and b <= 90:
            m.append(Int(b))
    var message_len = len(m)
    if message_len > 0 and message_len < GRID_SIZE:
        var gap_size = GRID_SIZE // message_len
        for i in range(message_len):
            var pos = i * gap_size + rng.rnd(gap_size + 1)
            grid.cells[pos] = m[i]
        return message_len
    return 0


def pad_right(s: String, width: Int) -> String:
    var r = s
    while r.byte_length() < width:
        r += " "
    return r


def try_location(mut grid: Grid, word: String, direction: Int, pos: Int) -> Int:
    var r = pos // N_COLS
    var c = pos % N_COLS
    var w = List[Int]()
    for b in word.as_bytes():
        w.append(Int(b))
    var length = len(w)
    var dx = dir_x(direction)
    var dy = dir_y(direction)

    # check bounds
    if (dx == 1 and (length + c) > N_COLS) or (dx == -1 and (length - 1) > c) or (dy == 1 and (length + r) > N_ROWS) or (dy == -1 and (length - 1) > r):
        return 0

    var rr = r
    var cc = c
    var overlaps = 0

    # check cells
    for i in range(length):
        var cur = grid.cells[rr * N_COLS + cc]
        if cur != 0 and cur != w[i]:
            return 0
        cc += dx
        rr += dy

    rr = r
    cc = c
    # place
    for i in range(length):
        if grid.cells[rr * N_COLS + cc] == w[i]:
            overlaps += 1
        else:
            grid.cells[rr * N_COLS + cc] = w[i]
        if i < length - 1:
            cc += dx
            rr += dy

    var letters_placed = length - overlaps
    if letters_placed > 0:
        grid.solutions.append(pad_right(word, 10) + " (" + String(c) + "," + String(r) + ")(" + String(cc) + "," + String(rr) + ")")
    return letters_placed


def try_place_word(mut grid: Grid, word: String, mut rng: Rng) -> Int:
    var rand_dir = rng.rnd(8)
    var rand_pos = rng.rnd(GRID_SIZE)
    for d in range(8):
        var direction = (d + rand_dir) % 8
        for p in range(GRID_SIZE):
            var pos = (p + rand_pos) % GRID_SIZE
            var placed = try_location(grid, word, direction, pos)
            if placed > 0:
                return placed
    return 0


def create_word_search(mut words: List[String], mut rng: Rng) -> Grid:
    var grid = Grid()
    var num_attempts = 0
    while num_attempts < 100:
        num_attempts += 1
        shuffle(words, rng)
        grid = Grid()
        var message_len = place_message(grid, "Rosetta Code", rng)
        var target = GRID_SIZE - message_len
        var cells_filled = 0
        for word in words:
            cells_filled += try_place_word(grid, word, rng)
            if cells_filled == target:
                if len(grid.solutions) >= MIN_WORDS:
                    grid.num_attempts = num_attempts
                    return grid^
                else:
                    break  # grid is full but we didn't pack enough words, start over
    return grid^


def print_result(grid: Grid):
    if grid.num_attempts == 0:
        print("No grid to display")
        return
    var size = len(grid.solutions)
    print("Attempts: " + String(grid.num_attempts))
    print("Number of words: " + String(size))
    print("\n     0  1  2  3  4  5  6  7  8  9\n")
    for r in range(N_ROWS):
        var line = String(r) + "   "
        for c in range(N_COLS):
            var v = grid.cells[r * N_COLS + c]
            if v == 0:
                line += "   "
            else:
                line += " " + chr(v) + " "
        print(line)
    print("")
    var i = 0
    while i < size - 1:
        print(grid.solutions[i] + "   " + grid.solutions[i + 1])
        i += 2
    if size % 2 == 1:
        print(grid.solutions[size - 1])


def main() raises:
    var rng = Rng()
    var words = read_words("rsc/unixdict.txt")
    var grid = create_word_search(words, rng)
    print_result(grid)
