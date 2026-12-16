// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Rule
{
    String state;
    char read;
    char write;
    char dir;
    String next;
}

// The tape is a window of cells with the head starting in the middle; lo..hi is the part visited so far.
fn void run_utm(String halt, String start, char blank, String input, Rule[] rules)
{
    char[512] tape;
    foreach (&c : tape) *c = blank;
    int lo = 256;
    int hi = 256;
    int pos = 256;
    foreach (i, c : input)
    {
        tape[256 + i] = c;
        hi = 256 + (int)i;
    }
    String st = start;
    while (true)
    {
        io::printf("%s \t ", st);
        for (int i = lo; i <= hi; i++)
        {
            if (i == pos)
            {
                io::printf("[%c] ", tape[i]);
            }
            else
            {
                io::printf("%c ", tape[i]);
            }
        }
        io::printn("");

        if (st == halt) break;
        int found = -1;
        foreach (k, rule : rules)
        {
            if (rule.state == st && rule.read == tape[pos])
            {
                found = (int)k;
                break;
            }
        }
        if (found < 0) break;
        Rule rule = rules[found];

        tape[pos] = rule.write;
        if (rule.dir == 'L') pos -= 1;
        if (rule.dir == 'R') pos += 1;
        if (pos < lo) lo = pos;
        if (pos > hi) hi = pos;
        st = rule.next;
    }
}

fn void main()
{
    io::printn("incr machine\n");
    Rule[2] incr = {
        { "q0", '1', '1', 'R', "q0" },
        { "q0", 'B', '1', 'S', "qf" },
    };
    run_utm("qf", "q0", 'B', "111", &incr);

    io::printn("\nbusy beaver\n");
    Rule[6] beaver = {
        { "a", '0', '1', 'R', "b" },
        { "a", '1', '1', 'L', "c" },
        { "b", '0', '1', 'L', "a" },
        { "b", '1', '1', 'R', "b" },
        { "c", '0', '1', 'L', "b" },
        { "c", '1', '1', 'S', "halt" },
    };
    run_utm("halt", "a", '0', "", &beaver);

    io::printn("\nsorting test\n");
    Rule[14] sorting = {
        { "A", '1', '1', 'R', "A" },
        { "A", '2', '3', 'R', "B" },
        { "A", '0', '0', 'L', "E" },
        { "B", '1', '1', 'R', "B" },
        { "B", '2', '2', 'R', "B" },
        { "B", '0', '0', 'L', "C" },
        { "C", '1', '2', 'L', "D" },
        { "C", '2', '2', 'L', "C" },
        { "C", '3', '2', 'L', "E" },
        { "D", '1', '1', 'L', "D" },
        { "D", '2', '2', 'L', "D" },
        { "D", '3', '1', 'R', "A" },
        { "E", '1', '1', 'L', "E" },
        { "E", '0', '0', 'R', "STOP" },
    };
    run_utm("STOP", "A", '0', "22212212121212", &sorting);
}
