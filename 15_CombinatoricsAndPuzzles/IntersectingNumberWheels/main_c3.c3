// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module intersecting_number_wheels;
import std::io;

struct Wheel {
    String seq;
    int pos;
}

fn char Wheel.cycle(&self) {
    char c = self.seq[self.pos];
    self.pos = (self.pos + 1) % (int)self.seq.len;
    return c;
}

struct Entry {
    char k;
    Wheel w;
}

fn Wheel* find(char k, Entry[] m) {
    foreach (&e : m) {
        if (e.k == k) return &e.w;
    }
    return null;
}

fn void print_one(char k, Entry[] m) {
    Wheel* w = find(k, m);
    if (!w) {
        io::printfn("Missing the wheel for: %c", k);
        return;
    }
    char c = w.cycle();
    if (c >= '0' && c <= '9') {
        io::printf(" %c", c);
    } else {
        print_one(c, m);
    }
}

fn void exec(char start, Entry[] m, String text) {
    io::printfn("Intersecting Number Wheel group:\n  %s\n  Generates:", text);
    io::printf("   ");
    for (int i = 0; i < 20; i++) {
        print_one(start, m);
    }
    io::printn(" ...\n");
}

fn int main() {
    Entry[1] m1 = { { 'A', { "123", 0 } } };
    exec('A', &m1, "A: 1 2 3");

    Entry[2] m2 = { { 'A', { "1B2", 0 } }, { 'B', { "34", 0 } } };
    exec('A', &m2, "A: 1 B 2; B: 3 4");

    Entry[2] m3 = { { 'A', { "1DD", 0 } }, { 'D', { "678", 0 } } };
    exec('A', &m3, "A: 1 D D; D: 6 7 8");

    Entry[3] m4 = { { 'A', { "1BC", 0 } }, { 'B', { "34", 0 } }, { 'C', { "5B", 0 } } };
    exec('A', &m4, "A: 1 B C; B: 3 4; C: 5 B");
    return 0;
}
