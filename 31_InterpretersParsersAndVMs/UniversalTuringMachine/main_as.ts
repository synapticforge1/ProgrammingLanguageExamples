// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Rule {
  constructor(
    public state: string,
    public read: string,
    public write: string,
    public dir: string,
    public next: string
  ) {}
}

function parse(lines: Array<string>): Array<Rule> {
  const rules = new Array<Rule>();
  for (let i = 0; i < lines.length; i++) {
    const raw = lines[i].split(" ");
    const p = new Array<string>();
    for (let j = 0; j < raw.length; j++) {
      if (raw[j].length > 0) p.push(raw[j]);
    }
    rules.push(new Rule(p[0], p[1], p[2], p[3], p[4]));
  }
  return rules;
}

function runUtm(halt: string, state: string, blank: string, tapeIn: Array<string>, ruleLines: Array<string>): void {
  const rules = parse(ruleLines);
  const tape = new Array<string>();
  for (let i = 0; i < tapeIn.length; i++) tape.push(tapeIn[i]);
  if (tape.length == 0) tape.push(blank);
  let pos = 0;
  let st = state;

  while (true) {
    let line = st + " \t ";
    for (let i = 0; i < tape.length; i++) {
      if (i == pos) line += "[" + tape[i] + "] ";
      else line += tape[i] + " ";
    }
    console.log(line);

    if (st == halt) break;
    let found = -1;
    for (let k = 0; k < rules.length; k++) {
      if (rules[k].state == st && rules[k].read == tape[pos]) {
        found = k;
        break;
      }
    }
    if (found < 0) break;
    const rule = rules[found];

    tape[pos] = rule.write;
    if (rule.dir == "left") {
      if (pos > 0) pos -= 1;
      else tape.unshift(blank);
    }
    if (rule.dir == "right") {
      pos += 1;
      if (pos >= tape.length) tape.push(blank);
    }
    st = rule.next;
  }
}

console.log("incr machine\n");
runUtm("qf", "q0", "B", ["1", "1", "1"], ["q0 1 1 right q0", "q0 B 1 stay  qf"]);

console.log("\nbusy beaver\n");
runUtm("halt", "a", "0", [], [
  "a 0 1 right b",
  "a 1 1 left  c",
  "b 0 1 left  a",
  "b 1 1 right b",
  "c 0 1 left  b",
  "c 1 1 stay  halt",
]);

console.log("\nsorting test\n");
runUtm("STOP", "A", "0", "2 2 2 1 2 2 1 2 1 2 1 2 1 2".split(" "), [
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
]);
