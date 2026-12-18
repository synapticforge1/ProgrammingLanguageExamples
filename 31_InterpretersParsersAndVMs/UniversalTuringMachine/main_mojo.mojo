# Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Rule(Copyable):
    var state: String
    var read: String
    var write: String
    var move: String
    var next: String

    def __init__(out self, line: String):
        var f = line.split()
        self.state = String(f[0])
        self.read = String(f[1])
        self.write = String(f[2])
        self.move = String(f[3])
        self.next = String(f[4])


def run_utm(
    halt: String,
    state: String,
    blank: String,
    rule_lines: List[String],
    var tape: List[String],
) raises:
    var rules: Dict[String, Rule] = {}
    for line in rule_lines:
        var r = Rule(line)
        rules[r.state + "\x00" + r.read] = r^
    if len(tape) == 0:
        tape.append(blank)
    var pos = 0
    var st = state

    while True:
        var out = st + " \t "
        for i in range(len(tape)):
            if i == pos:
                out += "[" + tape[i] + "] "
            else:
                out += tape[i] + " "
        print(out)

        if st == halt:
            break
        var key = st + "\x00" + tape[pos]
        if key not in rules:
            break

        var r = rules[key].copy()
        tape[pos] = r.write
        if r.move == "left":
            if pos > 0:
                pos -= 1
            else:
                tape.insert(0, blank)
        if r.move == "right":
            pos += 1
            if pos >= len(tape):
                tape.append(blank)
        st = r.next


def main() raises:
    print("incr machine\n")
    run_utm(
        "qf",
        "q0",
        "B",
        ["q0 1 1 right q0", "q0 B 1 stay  qf"],
        ["1", "1", "1"],
    )

    print("\nbusy beaver\n")
    run_utm(
        "halt",
        "a",
        "0",
        [
            "a 0 1 right b",
            "a 1 1 left  c",
            "b 0 1 left  a",
            "b 1 1 right b",
            "c 0 1 left  b",
            "c 1 1 stay  halt",
        ],
        [],
    )

    print("\nsorting test\n")
    var tape = [String(t) for t in "2 2 2 1 2 2 1 2 1 2 1 2 1 2".split()]
    run_utm(
        "STOP",
        "A",
        "0",
        [
            "A 1 1 right A",
            "A 2 3 right B",
            "A 0 0 left  E",
            "B 1 1 right B",
            "B 2 2 right B",
            "B 0 0 left  C",
            "C 1 2 left  D",
            "C 2 2 left  C",
            "C 3 2 left  E",
            "D 1 1 left  D",
            "D 2 2 left  D",
            "D 3 1 right A",
            "E 1 1 left  E",
            "E 0 0 right STOP",
        ],
        tape^,
    )
