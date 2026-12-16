// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Rule {
    let write: String
    let dir: String
    let next: String
}

func runUtm(halt: String, state: String, blank: String, tape tapeIn: [String], rules ruleLines: [String]) {
    var tape = tapeIn
    var pos = 0
    var st = state
    if tape.isEmpty { tape = [blank] }
    var rules: [String: Rule] = [:]
    for line in ruleLines {
        let p = line.split(separator: " ", omittingEmptySubsequences: true).map { String($0) }
        rules[p[0] + " " + p[1]] = Rule(write: p[2], dir: p[3], next: p[4])
    }

    while true {
        var out = st + " \t "
        for (i, v) in tape.enumerated() {
            out += (i == pos ? "[" + v + "] " : v + " ")
        }
        print(out)

        if st == halt { break }
        guard let rule = rules[st + " " + tape[pos]] else { break }

        tape[pos] = rule.write
        if rule.dir == "left" {
            if pos > 0 { pos -= 1 } else { tape.insert(blank, at: 0) }
        }
        if rule.dir == "right" {
            pos += 1
            if pos >= tape.count { tape.append(blank) }
        }
        st = rule.next
    }
}

print("incr machine\n")
runUtm(halt: "qf", state: "q0", blank: "B", tape: ["1", "1", "1"],
       rules: ["q0 1 1 right q0", "q0 B 1 stay  qf"])

print("\nbusy beaver\n")
runUtm(halt: "halt", state: "a", blank: "0", tape: [],
       rules: ["a 0 1 right b",
               "a 1 1 left  c",
               "b 0 1 left  a",
               "b 1 1 right b",
               "c 0 1 left  b",
               "c 1 1 stay  halt"])

print("\nsorting test\n")
runUtm(halt: "STOP", state: "A", blank: "0",
       tape: "2 2 2 1 2 2 1 2 1 2 1 2 1 2".split(separator: " ").map { String($0) },
       rules: ["A 1 1 right A",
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
               "E 0 0 right STOP"])
