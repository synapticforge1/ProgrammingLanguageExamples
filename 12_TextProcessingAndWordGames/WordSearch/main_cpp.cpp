// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <array>
#include <cstdlib>
#include <cstdint>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

const int dirs[8][2] = {{1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1}};
const int n_rows = 10;
const int n_cols = 10;
const int grid_size = n_rows * n_cols;
const int min_words = 25;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
static uint32_t state = 12345;

// Next pseudo-random integer in 0..n-1.
static int rnd(int n) {
    state = state * 1664525u + 1013904223u;
    return static_cast<int>((state >> 8) % static_cast<uint32_t>(n));
}

static void shuffle(std::vector<std::string>& a) {
    for (int i = static_cast<int>(a.size()) - 1; i > 0; i--) {
        int j = rnd(i + 1);
        std::swap(a[i], a[j]);
    }
}

class Grid {
public:
    Grid() : num_attempts(0) {
        for (auto& row : cells) row.fill(' ');
    }
    int num_attempts;
    std::array<std::array<char, n_cols>, n_rows> cells;
    std::vector<std::string> solutions;
};

std::vector<std::string> read_words(const std::string& filename) {
    std::ifstream in(filename);
    if (!in) {
        std::cerr << "Cannot open file " << filename << '\n';
        std::exit(1);
    }
    std::vector<std::string> words;
    std::string line;
    while (std::getline(in, line)) {
        size_t b = line.find_first_not_of(" \t\r\n");
        size_t e = line.find_last_not_of(" \t\r\n");
        std::string s = b == std::string::npos ? "" : line.substr(b, e - b + 1);
        if (s.size() < 3 || s.size() > static_cast<size_t>(std::max(n_rows, n_cols))) continue;
        if (std::all_of(s.begin(), s.end(), [](char ch) { return ch >= 'a' && ch <= 'z'; })) words.push_back(s);
    }
    return words;
}

int place_message(Grid& grid, const std::string& msg) {
    std::string clean;
    for (char ch : msg) {
        if (ch >= 'a' && ch <= 'z') ch = static_cast<char>(ch - 32);
        if (ch >= 'A' && ch <= 'Z') clean += ch;
    }
    int message_len = static_cast<int>(clean.size());
    if (message_len > 0 && message_len < grid_size) {
        int gap_size = grid_size / message_len;
        for (int i = 0; i < message_len; i++) {
            int pos = i * gap_size + rnd(gap_size + 1);
            grid.cells[pos / n_cols][pos % n_cols] = clean[i];
        }
        return message_len;
    }
    return 0;
}

int try_location(Grid& grid, const std::string& word, int dir, int pos) {
    int r = pos / n_cols;
    int c = pos % n_cols;
    int len = static_cast<int>(word.size());

    // check bounds
    if ((dirs[dir][0] == 1 && (len + c) > n_cols) || (dirs[dir][0] == -1 && (len - 1) > c) ||
        (dirs[dir][1] == 1 && (len + r) > n_rows) || (dirs[dir][1] == -1 && (len - 1) > r))
        return 0;

    int rr = r, cc = c, i, overlaps = 0;

    // check cells
    for (i = 0; i < len; i++) {
        if (grid.cells[rr][cc] != ' ' && grid.cells[rr][cc] != word[i]) return 0;
        cc += dirs[dir][0];
        rr += dirs[dir][1];
    }

    // place
    rr = r;
    cc = c;
    for (i = 0; i < len; i++) {
        if (grid.cells[rr][cc] == word[i]) overlaps++;
        else grid.cells[rr][cc] = word[i];
        if (i < len - 1) {
            cc += dirs[dir][0];
            rr += dirs[dir][1];
        }
    }

    int letters_placed = len - overlaps;
    if (letters_placed > 0) {
        std::string pad = word;
        pad.resize(std::max<size_t>(10, word.size()), ' ');
        grid.solutions.push_back(pad + " (" + std::to_string(c) + "," + std::to_string(r) + ")(" +
                                 std::to_string(cc) + "," + std::to_string(rr) + ")");
    }
    return letters_placed;
}

int try_place_word(Grid& grid, const std::string& word) {
    int rand_dir = rnd(8);
    int rand_pos = rnd(grid_size);
    for (int d = 0; d < 8; d++) {
        int dir = (d + rand_dir) % 8;
        for (int p = 0; p < grid_size; p++) {
            int pos = (p + rand_pos) % grid_size;
            int letters_placed = try_location(grid, word, dir, pos);
            if (letters_placed > 0) return letters_placed;
        }
    }
    return 0;
}

Grid create_word_search(std::vector<std::string>& words) {
    Grid grid;
    int num_attempts = 0;
    while (++num_attempts <= 100) {
        shuffle(words);
        grid = Grid();
        int message_len = place_message(grid, "Rosetta Code");
        int target = grid_size - message_len;
        int cells_filled = 0;
        for (const auto& word : words) {
            cells_filled += try_place_word(grid, word);
            if (cells_filled == target) {
                if (static_cast<int>(grid.solutions.size()) >= min_words) {
                    grid.num_attempts = num_attempts;
                    return grid;
                }
                break; // grid is full but we didn't pack enough words, start over
            }
        }
    }
    return grid;
}

void print_result(const Grid& grid) {
    if (grid.num_attempts == 0) {
        std::cout << "No grid to display\n";
        return;
    }
    size_t size = grid.solutions.size();
    std::cout << "Attempts: " << grid.num_attempts << '\n';
    std::cout << "Number of words: " << size << '\n';
    std::cout << "\n     0  1  2  3  4  5  6  7  8  9\n\n";
    for (int r = 0; r < n_rows; r++) {
        std::cout << r << "   ";
        for (int c = 0; c < n_cols; c++) std::cout << ' ' << grid.cells[r][c] << ' ';
        std::cout << '\n';
    }
    std::cout << '\n';
    for (size_t i = 0; i + 1 < size; i += 2) std::cout << grid.solutions[i] << "   " << grid.solutions[i + 1] << '\n';
    if (size % 2 == 1) std::cout << grid.solutions[size - 1] << '\n';
}

int main() {
    std::vector<std::string> words = read_words("rsc/unixdict.txt");
    print_result(create_word_search(words));
    return 0;
}
