---
[dependencies]
---
// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn cut_it(mut h: usize, mut w: usize) -> u64 {
    let dirs: [[isize; 2]; 4] = [[1, 0], [-1, 0], [0, -1], [0, 1]];
    if h % 2 == 1 {
        std::mem::swap(&mut h, &mut w);
    }
    if h % 2 == 1 {
        return 0;
    }
    if w == 1 {
        return 1;
    }

    let next_offsets: [isize; 4] = [
        (w + 1) as isize,
        -((w + 1) as isize),
        -1,
        1,
    ];
    let blen = (h + 1) * (w + 1) - 1;
    let mut grid: Vec<bool> = vec![false; blen + 1];

    fn walk(
        y: usize,
        x: usize,
        count: u64,
        grid: &mut Vec<bool>,
        h: usize,
        w: usize,
        next_offsets: &[isize; 4],
        blen: usize,
        dirs: &[[isize; 2]; 4],
    ) -> u64 {
        if y == 0 || y == h || x == 0 || x == w {
            return count + 1;
        }

        let t = y * (w + 1) + x;
        grid[t] = true;
        grid[blen - t] = true;

        let mut new_count = count;
        for i in 0..4 {
            let offset = next_offsets[i];
            if offset < 0 {
                // For negative offsets, we know t + offset >= 0 because of symmetry
                let nt = (t as isize + offset) as usize;
                if !grid[nt] {
                    let ny = (y as isize + dirs[i][0]) as usize;
                    let nx = (x as isize + dirs[i][1]) as usize;
                    new_count = walk(ny, nx, new_count, grid, h, w, next_offsets, blen, dirs);
                }
            } else {
                let nt = t.checked_add(offset as usize);
                if let Some(nt_idx) = nt {
                    if nt_idx < grid.len() && !grid[nt_idx] {
                        let ny = (y as isize + dirs[i][0]) as usize;
                        let nx = (x as isize + dirs[i][1]) as usize;
                        new_count = walk(ny, nx, new_count, grid, h, w, next_offsets, blen, dirs);
                    }
                }
            }
        }

        grid[t] = false;
        grid[blen - t] = false;
        new_count
    }

    let t = (h / 2) * (w + 1) + (w / 2);
    let mut count: u64 = 0;
    if w % 2 == 1 {
        grid[t] = true;
        grid[t + 1] = true;
        count = walk(h / 2, w / 2 - 1, count, &mut grid, h, w, &next_offsets, blen, &dirs);
        let res = count;
        count = 0;
        count = walk(h / 2 - 1, w / 2, count, &mut grid, h, w, &next_offsets, blen, &dirs);
        res + count * 2
    } else {
        grid[t] = true;
        count = walk(h / 2, w / 2 - 1, count, &mut grid, h, w, &next_offsets, blen, &dirs);
        if h == w {
            count * 2
        } else {
            count = walk(h / 2 - 1, w / 2, count, &mut grid, h, w, &next_offsets, blen, &dirs);
            count
        }
    }
}

fn main() {
    for w in 1..10 {
        for h in 1..=w {
            if (w * h) % 2 == 0 {
                println!("{} x {}: {}", w, h, cut_it(w, h));
            }
        }
    }
}