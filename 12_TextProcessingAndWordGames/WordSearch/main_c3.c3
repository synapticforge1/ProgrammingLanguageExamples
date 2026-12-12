// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module wordsearch;
import std::io, std::collections::list;

const int N_ROWS = 10;
const int N_COLS = 10;
const int GRID_SIZE = N_ROWS * N_COLS;
const int MIN_WORDS = 25;

const int[2][8] DIRS = { {1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1} };

struct Grid
{
    int num_attempts;
    char[N_COLS][N_ROWS] cells;
    List{String} solutions;
}

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
uint state = 12345;

// Next pseudo-random integer in 0..n-1.
fn int rnd(int n)
{
    state = state * 1664525u + 1013904223u;
    return (int)((state >> 8) % (uint)n);
}

fn void shuffle(List{String}* a)
{
    for (int i = (int)a.len() - 1; i > 0; i--)
    {
        int j = rnd(i + 1);
        String t = (*a)[i];
        (*a)[i] = (*a)[j];
        (*a)[j] = t;
    }
}

fn List{String} read_words(String filename)
{
    String text = (String)file::load_temp(filename)!!;
    List{String} words;
    foreach (line : text.tsplit("\n"))
    {
        String w = line.trim();
        if (w.len < 3 || w.len > N_COLS) continue;
        bool ok = true;
        foreach (ch : w)
        {
            if (ch < 'a' || ch > 'z') { ok = false; break; }
        }
        if (ok) words.push(w);
    }
    return words;
}

fn void Grid.init_cells(&self)
{
    self.num_attempts = 0;
    self.solutions.clear();
    foreach (&row : self.cells) (*row)[..] = ' ';
}

fn int Grid.place_message(&self, String msg)
{
    char[64] clean;
    int m = 0;
    foreach (ch : msg)
    {
        char c = ch;
        if (c >= 'a' && c <= 'z') c -= 32;
        if (c >= 'A' && c <= 'Z') clean[m++] = c;
    }
    if (m > 0 && m < GRID_SIZE)
    {
        int gap_size = GRID_SIZE / m;
        for (int i = 0; i < m; i++)
        {
            int pos = i * gap_size + rnd(gap_size + 1);
            self.cells[pos / N_COLS][pos % N_COLS] = clean[i];
        }
        return m;
    }
    return 0;
}

fn int Grid.try_location(&self, String word, int direction, int pos)
{
    int r = pos / N_COLS;
    int c = pos % N_COLS;
    int length = (int)word.len;
    int dc = DIRS[direction][0];
    int dr = DIRS[direction][1];

    // check bounds
    if ((dc == 1 && (length + c) > N_COLS) || (dc == -1 && (length - 1) > c) ||
        (dr == 1 && (length + r) > N_ROWS) || (dr == -1 && (length - 1) > r))
    {
        return 0;
    }

    int rr = r;
    int cc = c;
    int i = 0;
    int overlaps = 0;

    // check cells
    while (i < length)
    {
        if (self.cells[rr][cc] != ' ' && self.cells[rr][cc] != word[i]) return 0;
        cc += dc;
        rr += dr;
        i++;
    }

    rr = r;
    cc = c;
    i = 0;
    // place
    while (i < length)
    {
        if (self.cells[rr][cc] == word[i])
        {
            overlaps++;
        }
        else
        {
            self.cells[rr][cc] = word[i];
        }
        if (i < length - 1)
        {
            cc += dc;
            rr += dr;
        }
        i++;
    }

    int placed = length - overlaps;
    if (placed > 0)
    {
        self.solutions.push(string::format(mem, "%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr));
    }
    return placed;
}

fn int Grid.try_place_word(&self, String word)
{
    int rand_dir = rnd(8);
    int rand_pos = rnd(GRID_SIZE);
    for (int d = 0; d < 8; d++)
    {
        int direction = (d + rand_dir) % 8;
        for (int p = 0; p < GRID_SIZE; p++)
        {
            int pos = (p + rand_pos) % GRID_SIZE;
            int placed = self.try_location(word, direction, pos);
            if (placed > 0) return placed;
        }
    }
    return 0;
}

fn void create_word_search(Grid* g, List{String}* words)
{
    int num_attempts = 0;
    while (num_attempts < 100)
    {
        num_attempts++;
        shuffle(words);
        g.init_cells();
        int message_len = g.place_message("Rosetta Code");
        int target = GRID_SIZE - message_len;
        int cells_filled = 0;
        foreach (word : *words)
        {
            cells_filled += g.try_place_word(word);
            if (cells_filled == target)
            {
                if (g.solutions.len() >= MIN_WORDS)
                {
                    g.num_attempts = num_attempts;
                    return;
                }
                break; // grid is full but we didn't pack enough words, start over
            }
        }
    }
}

fn void print_result(Grid* g)
{
    if (g.num_attempts == 0)
    {
        io::printn("No grid to display");
        return;
    }
    int size = (int)g.solutions.len();
    io::printfn("Attempts: %d", g.num_attempts);
    io::printfn("Number of words: %d", size);
    io::printn("\n     0  1  2  3  4  5  6  7  8  9\n");
    for (int r = 0; r < N_ROWS; r++)
    {
        io::printf("%d   ", r);
        for (int c = 0; c < N_COLS; c++) io::printf(" %c ", g.cells[r][c]);
        io::printn("");
    }
    io::printn("");
    for (int i = 0; i + 1 < size; i += 2) io::printfn("%s   %s", g.solutions[(sz)i], g.solutions[(sz)i + 1]);
    if (size % 2 == 1) io::printn(g.solutions[(sz)size - 1]);
}

fn int main()
{
    List{String} words = read_words("rsc/unixdict.txt");
    Grid g;
    create_word_search(&g, &words);
    print_result(&g);
    return 0;
}
