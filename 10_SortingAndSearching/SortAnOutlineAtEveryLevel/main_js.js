// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Outline {
  constructor(text) {
    this.nodes = [];
    this.indent = "    ";
    const lines = text.split("\n");
    for (const l of lines) {
      const [blank] = Outline.splitLine(l);
      if (blank) { this.indent = blank; break; }
    }
    if (this.indent.includes(" ") && this.indent.includes("\t")) throw new Error("Mixed tabs and spaces are not allowed");
    this.nodes.push({ text: "", level: 0, parent: -1 });
    let parent = 0, prev = 0;
    lines.forEach((l, i) => {
      const [blank, content] = Outline.splitLine(l);
      const cur = Math.floor(blank.length / this.indent.length);
      if (cur * this.indent.length !== blank.length) throw new Error(`Invalid indentation on line ${i}`);
      if (cur > prev) parent = i;
      else if (cur < prev) parent = this.nodes.findLastIndex((n) => n.level === cur);
      prev = cur;
      this.nodes.push({ text: content, level: cur + 1, parent });
    });
  }

  // like the Python split_line: all-blank lines give (line, " ")
  static splitLine(line) {
    for (let i = 0; i < line.length; i++) if (line[i] !== " " && line[i] !== "\t") return [line.slice(0, i), line.slice(i)];
    return [line, " "];
  }

  // mode: 0 as given, 1 ascending, 2 descending
  render(n, mode) {
    let out = this.indent.repeat(this.nodes[n].level) + this.nodes[n].text + "\n";
    const kids = this.nodes.map((_, i) => i).filter((i) => this.nodes[i].parent === n);
    const t = (i) => this.nodes[i].text;
    if (mode === 1) kids.sort((a, b) => (t(a) < t(b) ? -1 : t(a) > t(b) ? 1 : 0));
    if (mode === 2) kids.sort((a, b) => (t(a) > t(b) ? -1 : t(a) < t(b) ? 1 : 0));
    for (const k of kids) out += this.render(k, mode);
    return out;
  }

  str(mode) { return this.render(0, mode); }
}

const spaces = new Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
const tabs = new Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
console.log(`Given the text containing spaces: ${spaces.str(0)}`);
console.log(`The ascending sorted text is: ${spaces.str(1)}`);
console.log(`The descending sorted text is: ${spaces.str(2)}`);
console.log(`Given the text containing tabs: ${tabs.str(0)}`);
console.log(`The ascending sorted text is: ${tabs.str(1)}`);
console.log(`The descending sorted text is: ${tabs.str(2)}`);

console.log("Trying to parse the first bad outline:");
try { new Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu"); }
catch (e) { console.log(`Error: ${e.message}`); }
console.log("Trying to parse the second bad outline:");
try { new Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon"); }
catch (e) { console.log(`Error: ${e.message}`); }
