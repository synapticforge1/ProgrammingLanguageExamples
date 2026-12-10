// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int[,] DIRS = { {1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1} };
const int N_ROWS = 10;
const int N_COLS = 10;
const int GRID_SIZE = 100;
const int MIN_WORDS = 25;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
uint32 lcg_state = 12345;

// Next pseudo-random integer in 0..n-1.
int rnd(int n) {
    lcg_state = lcg_state * 1664525 + 1013904223;
    return (int) ((lcg_state >> 8) % (uint32) n);
}

void shuffle(string[] a) {
    for (int i = a.length - 1; i > 0; i--) {
        int j = rnd(i + 1);
        string t = a[i];
        a[i] = a[j];
        a[j] = t;
    }
}

class Grid {
    public int num_attempts = 0;
    public char[] cells = new char[GRID_SIZE];
    public string[] solutions = {};

    public Grid() {
        for (int i = 0; i < GRID_SIZE; i++) cells[i] = ' ';
    }
}

string[] read_words(string filename) {
    string contents;
    try {
        FileUtils.get_contents(filename, out contents);
    } catch (FileError e) {
        stderr.printf("cannot read %s\n", filename);
        return {};
    }
    string[] words = {};
    foreach (unowned string line in contents.split("\n")) {
        string s = line.strip().down();
        if (s.length < 3 || s.length > N_COLS) continue;
        bool ok = true;
        for (int i = 0; i < s.length; i++) {
            if (s[i] < 'a' || s[i] > 'z') { ok = false; break; }
        }
        if (ok) words += s;
    }
    return words;
}

int place_message(Grid grid, string msg) {
    var sb = new StringBuilder();
    foreach (char ch in msg.up().to_utf8()) {
        if (ch >= 'A' && ch <= 'Z') sb.append_c(ch);
    }
    string clean = sb.str;
    int message_len = clean.length;
    if (message_len > 0 && message_len < GRID_SIZE) {
        int gap_size = GRID_SIZE / message_len;
        for (int i = 0; i < message_len; i++) {
            int pos = i * gap_size + rnd(gap_size + 1);
            grid.cells[pos] = (char) clean[i];
        }
        return message_len;
    }
    return 0;
}

int try_location(Grid grid, string word, int dir, int pos) {
    int r = pos / N_COLS;
    int c = pos % N_COLS;
    int length = word.length;
    int dc = DIRS[dir, 0];
    int dr = DIRS[dir, 1];

    // check bounds
    if ((dc == 1 && (length + c) > N_COLS) || (dc == -1 && (length - 1) > c)
        || (dr == 1 && (length + r) > N_ROWS) || (dr == -1 && (length - 1) > r))
        return 0;

    int rr = r;
    int cc = c;
    int overlaps = 0;

    // check cells
    for (int i = 0; i < length; i++) {
        char cell = grid.cells[rr * N_COLS + cc];
        if (cell != ' ' && cell != word[i]) return 0;
        cc += dc;
        rr += dr;
    }

    rr = r;
    cc = c;
    // place
    for (int i = 0; i < length; i++) {
        if (grid.cells[rr * N_COLS + cc] == word[i]) {
            overlaps++;
        } else {
            grid.cells[rr * N_COLS + cc] = (char) word[i];
        }
        if (i < length - 1) {
            cc += dc;
            rr += dr;
        }
    }

    int letters_placed = length - overlaps;
    if (letters_placed > 0) {
        grid.solutions += "%-10s (%d,%d)(%d,%d)".printf(word, c, r, cc, rr);
    }
    return letters_placed;
}

int try_place_word(Grid grid, string word) {
    int rand_dir = rnd(8);
    int rand_pos = rnd(GRID_SIZE);
    for (int d = 0; d < 8; d++) {
        int dir = (d + rand_dir) % 8;
        for (int p = 0; p < GRID_SIZE; p++) {
            int pos = (p + rand_pos) % GRID_SIZE;
            int letters_placed = try_location(grid, word, dir, pos);
            if (letters_placed > 0) return letters_placed;
        }
    }
    return 0;
}

Grid create_word_search(string[] words) {
    Grid grid = new Grid();
    int num_attempts = 0;
    while (num_attempts < 100) {
        num_attempts++;
        shuffle(words);
        grid = new Grid();
        int message_len = place_message(grid, "Rosetta Code");
        int target = GRID_SIZE - message_len;
        int cells_filled = 0;
        foreach (unowned string word in words) {
            cells_filled += try_place_word(grid, word);
            if (cells_filled == target) {
                if (grid.solutions.length >= MIN_WORDS) {
                    grid.num_attempts = num_attempts;
                    return grid;
                }
                break; // grid is full but we didn't pack enough words, start over
            }
        }
    }
    return grid;
}

void print_result(Grid grid) {
    if (grid.num_attempts == 0) {
        print("No grid to display\n");
        return;
    }
    int size = grid.solutions.length;
    print("Attempts: %d\n", grid.num_attempts);
    print("Number of words: %d\n", size);
    print("\n     0  1  2  3  4  5  6  7  8  9\n\n");
    for (int r = 0; r < N_ROWS; r++) {
        print("%d   ", r);
        for (int c = 0; c < N_COLS; c++) print(" %c ", grid.cells[r * N_COLS + c]);
        print("\n");
    }
    print("\n");
    for (int i = 0; i + 1 < size; i += 2) {
        print("%s   %s\n", grid.solutions[i], grid.solutions[i + 1]);
    }
    if (size % 2 == 1) print("%s\n", grid.solutions[size - 1]);
}

void main() {
    string[] words = read_words("rsc/unixdict.txt");
    print_result(create_word_search(words));
}
