---
[dependencies]
regex = "1"
---
// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use regex::Regex;
use std::fs::File;
use std::io::{BufRead, BufReader};

const N_ROWS: usize = 10;
const N_COLS: usize = 10;
const GRID_SIZE: usize = N_ROWS * N_COLS;
const MIN_WORDS: usize = 25;
const DIRS: [[i32; 2]; 8] = [[1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]];

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
struct Lcg(u32);

impl Lcg {
    // Next pseudo-random integer in 0..n-1.
    fn rnd(&mut self, n: usize) -> usize {
        self.0 = self.0.wrapping_mul(1664525).wrapping_add(1013904223);
        ((self.0 >> 8) as usize) % n
    }

    fn shuffle<T>(&mut self, a: &mut [T]) {
        for i in (1..a.len()).rev() {
            let j = self.rnd(i + 1);
            a.swap(i, j);
        }
    }
}

struct Grid {
    cells: [[char; N_COLS]; N_ROWS],
    solutions: Vec<String>,
    num_attempts: usize,
}

impl Grid {
    fn new() -> Self {
        Self {
            cells: [[' '; N_COLS]; N_ROWS],
            solutions: Vec::new(),
            num_attempts: 0,
        }
    }
}

fn read_words(filename: &str) -> Vec<String> {
    let file = File::open(filename).expect("Could not open file");
    let reader = BufReader::new(file);
    let max_len = N_ROWS.max(N_COLS);
    let re = Regex::new(&format!(r"^[a-z]{{3,{}}}$", max_len)).unwrap();

    reader.lines()
        .filter_map(|line| line.ok())
        .map(|l| l.trim().to_lowercase())
        .filter(|s| re.is_match(s))
        .collect()
}

fn place_message(grid: &mut Grid, msg: &str, rng: &mut Lcg) -> usize {
    let clean_msg: Vec<char> = msg.to_uppercase()
        .chars()
        .filter(|c| c.is_ascii_alphabetic())
        .collect();
    
    if clean_msg.is_empty() || clean_msg.len() >= GRID_SIZE { return 0; }

    let gap_size = GRID_SIZE / clean_msg.len();

    for (i, &ch) in clean_msg.iter().enumerate() {
        let pos = i * gap_size + rng.rnd(gap_size + 1);
        grid.cells[pos / N_COLS][pos % N_COLS] = ch;
    }
    clean_msg.len()
}

fn try_location(grid: &mut Grid, word: &str, dir_idx: usize, pos: usize) -> usize {
    let r = pos / N_COLS;
    let c = pos % N_COLS;
    let length = word.len();
    let [dc, dr] = DIRS[dir_idx];

    // Check bounds
    if (dc == 1 && (length + c) > N_COLS) || (dc == -1 && (length - 1) > c) ||
       (dr == 1 && (length + r) > N_ROWS) || (dr == -1 && (length - 1) > r) {
        return 0;
    }

    let word_chars: Vec<char> = word.chars().collect();
    let (mut rr, mut cc) = (r as i32, c as i32);

    // Check cells
    for i in 0..length {
        let cell = grid.cells[rr as usize][cc as usize];
        if cell != ' ' && cell != word_chars[i] { return 0; }
        rr += dr; cc += dc;
    }

    // Place word
    let (mut rr, mut cc) = (r as i32, c as i32);
    let mut overlaps = 0;
    for i in 0..length {
        if grid.cells[rr as usize][cc as usize] == word_chars[i] {
            overlaps += 1;
        } else {
            grid.cells[rr as usize][cc as usize] = word_chars[i];
        }
        if i < length - 1 { rr += dr; cc += dc; }
    }

    let placed = length - overlaps;
    if placed > 0 {
        grid.solutions.push(format!("{:<10} ({},{})({},{})", word, c, r, cc, rr));
    }
    placed
}

fn print_result(grid: &Grid) {
    if grid.num_attempts == 0 {
        println!("No grid to display");
        return;
    }

    println!("Attempts: {}", grid.num_attempts);
    println!("Number of words: {}", grid.solutions.len());
    println!("\n     0  1  2  3  4  5  6  7  8  9\n");

    for r in 0..N_ROWS {
        print!("{}   ", r);
        for c in 0..N_COLS {
            print!(" {} ", grid.cells[r][c]);
        }
        println!();
    }
    println!();

    for chunk in grid.solutions.chunks(2) {
        if chunk.len() == 2 {
            println!("{}   {}", chunk[0], chunk[1]);
        } else {
            println!("{}", chunk[0]);
        }
    }
}

fn main() {
    let mut words = read_words("rsc/unixdict.txt");
    let mut rng = Lcg(12345);

    for attempt in 1..=100 {
        rng.shuffle(&mut words);
        let mut grid = Grid::new();
        let msg_len = place_message(&mut grid, "Rosetta Code", &mut rng);
        let target = GRID_SIZE - msg_len;

        let mut filled = 0;
        for word in &words {
            let rand_dir = rng.rnd(DIRS.len());
            let rand_pos = rng.rnd(GRID_SIZE);

            'outer: for d in 0..DIRS.len() {
                let dir = (d + rand_dir) % DIRS.len();
                for p in 0..GRID_SIZE {
                    let pos = (p + rand_pos) % GRID_SIZE;
                    let placed = try_location(&mut grid, word, dir, pos);
                    if placed > 0 {
                        filled += placed;
                        break 'outer;
                    }
                }
            }

            if filled == target {
                if grid.solutions.len() >= MIN_WORDS {
                    grid.num_attempts = attempt; // Now this field is used
                    print_result(&grid);
                    return;
                } else { break; }
            }
        }
    }
    println!("Failed to generate grid within 100 attempts.");
}
