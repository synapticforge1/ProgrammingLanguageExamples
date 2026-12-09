---
[dependencies]
---

struct Narcissistics {
    max_len: usize,
    power: [u64; 10],
    dsum: Vec<u64>,
    count: [u32; 10],
    len: u32,
    results: Vec<u64>,
}

impl Narcissistics {
    fn new(max_len: usize) -> Self {
        Self {
            max_len,
            power: [0; 10],
            dsum: vec![0; max_len + 1],
            count: [0; 10],
            len: 0,
            results: Vec::new(),
        }
    }

    fn check_perm(&mut self) {
        let mut out = [0u32; 10];
        let s = self.dsum[0].to_string();
        let bytes = s.as_bytes();

        for &byte in bytes {
            let digit = (byte - b'0') as usize;
            out[digit] += 1;
            if out[digit] > self.count[digit] {
                return;
            }
        }

        if s.len() == self.len as usize {
            self.results.push(self.dsum[0]);
        }
    }

    fn narc2(&mut self, pos: usize, mut d: usize) {
        if pos == 0 {
            self.check_perm();
            return;
        }

        loop {
            self.dsum[pos - 1] = self.dsum[pos] + self.power[d];
            self.count[d] += 1;
            self.narc2(pos - 1, d);
            self.count[d] -= 1;

            if d == 0 {
                break;
            }
            d -= 1;
        }
    }

    pub fn show(&mut self, n: u32) {
        self.len = n;
        self.results.clear();

        // Calculate powers for the current length
        for i in 0..10 {
            self.power[i] = (i as u64).pow(n);
        }

        self.dsum[n as usize] = 0;
        self.narc2(n as usize, 9);

        // Sort and format output
        self.results.sort_unstable();

        print!("length {}: ", n);
        for res in &self.results {
            print!("{} ", res);
        }
        println!();
    }
}

fn main() {
    let mut narc = Narcissistics::new(8);
    // Mimicking the TypeScript loop logic: from 0 to max_len - 1
    for i in 0..narc.max_len + 1 {
        narc.show(i as u32);
    }
}
