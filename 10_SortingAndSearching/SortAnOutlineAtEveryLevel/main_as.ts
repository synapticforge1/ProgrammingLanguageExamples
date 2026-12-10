// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
  constructor(public text: string, public level: i32, public parent: i32) {}
}

class Outline {
  nodes: Node[] = [];
  indent: string = "    ";
  error: string = "";
}

// like the Python split_line: all-blank lines give (line, " ")
function blankLength(line: string): i32 {
  for (let i: i32 = 0; i < line.length; i++) {
    const c = line.charCodeAt(i);
    if (c != 32 && c != 9) return i;
  }
  return -1;
}

function parse(text: string): Outline {
  const o = new Outline();
  const lines = text.split("\n");
  for (let i = 0; i < lines.length; i++) {
    let n = blankLength(lines[i]);
    if (n < 0) n = lines[i].length;
    if (n > 0) {
      o.indent = lines[i].slice(0, n);
      break;
    }
  }
  if (o.indent.includes(" ") && o.indent.includes("\t")) {
    o.error = "Mixed tabs and spaces are not allowed";
    return o;
  }
  o.nodes.push(new Node("", 0, -1));
  let parent: i32 = 0;
  let prev: i32 = 0;
  for (let i: i32 = 0; i < lines.length; i++) {
    const line = lines[i];
    let n = blankLength(line);
    let blank: string;
    let content: string;
    if (n < 0) {
      blank = line;
      content = " ";
    } else {
      blank = line.slice(0, n);
      content = line.slice(n);
    }
    const cur: i32 = blank.length / o.indent.length;
    if (cur * o.indent.length != blank.length) {
      o.error = "Invalid indentation on line " + i.toString();
      return o;
    }
    if (cur > prev) {
      parent = i;
    } else if (cur < prev) {
      parent = -1;
      for (let k: i32 = o.nodes.length - 1; k >= 0; k--) {
        if (o.nodes[k].level == cur) {
          parent = k;
          break;
        }
      }
    }
    prev = cur;
    o.nodes.push(new Node(content, cur + 1, parent));
  }
  return o;
}

// mode: 0 as given, 1 ascending, 2 descending
function render(o: Outline, n: i32, mode: i32): string {
  let out = o.indent.repeat(o.nodes[n].level) + o.nodes[n].text + "\n";
  const kids: i32[] = [];
  for (let i: i32 = 0; i < o.nodes.length; i++) {
    if (o.nodes[i].parent == n) kids.push(i);
  }
  // insertion sort keeps equal keys in their original order
  if (mode != 0) {
    for (let i = 1; i < kids.length; i++) {
      let j = i;
      while (j > 0) {
        const a = o.nodes[kids[j - 1]].text;
        const b = o.nodes[kids[j]].text;
        const outOfOrder = mode == 1 ? a > b : a < b;
        if (!outOfOrder) break;
        const tmp = kids[j - 1];
        kids[j - 1] = kids[j];
        kids[j] = tmp;
        j--;
      }
    }
  }
  for (let i = 0; i < kids.length; i++) out += render(o, kids[i], mode);
  return out;
}

const spaces = parse("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
const tabs = parse("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
console.log("Given the text containing spaces: " + render(spaces, 0, 0));
console.log("The ascending sorted text is: " + render(spaces, 0, 1));
console.log("The descending sorted text is: " + render(spaces, 0, 2));
console.log("Given the text containing tabs: " + render(tabs, 0, 0));
console.log("The ascending sorted text is: " + render(tabs, 0, 1));
console.log("The descending sorted text is: " + render(tabs, 0, 2));

console.log("Trying to parse the first bad outline:");
const bad1 = parse("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu");
if (bad1.error.length > 0) console.log("Error: " + bad1.error);
console.log("Trying to parse the second bad outline:");
const bad2 = parse("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
if (bad2.error.length > 0) console.log("Error: " + bad2.error);
