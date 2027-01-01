// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): fields are declared in the class body and a constant object replaces the enum, because Node only strips types.
const Sort = {
    ASCENDING: 1,
    DESCENDING: 2,
} as const;
type Sort = (typeof Sort)[keyof typeof Sort];

class OutlineEntry {
  children: OutlineEntry[] = [];

  text: string;
  level: number;
  parent: OutlineEntry | null;

  constructor(
    text: string,
    level: number,
    parent: OutlineEntry | null,
  ) {
    this.text = text;
    this.level = level;
    this.parent = parent;
  }

  // Mirroring Python sort logic
  sort(sortType: Sort, level: number): OutlineEntry {
    for (const child of this.children) {
      child.sort(sortType, level);
    }

    if (level === 0 || level === this.level) {
      this.children.sort((a, b) => {
        const res = a.text.localeCompare(b.text);
        return sortType === Sort.ASCENDING ? res : -res;
      });
    }
    return this;
  }

  // Mirroring Python to_string: base_indent * self.level + self.text + "\n"
  toString(baseIndent: string): string {
    let result = baseIndent.repeat(this.level) + this.text + "\n";
    for (const child of this.children) {
      result += child.toString(baseIndent);
    }
    return result;
  }
}

class Outline {
  root: OutlineEntry;
  baseIndent: string;

  constructor(root: OutlineEntry, baseIndent: string) {
    this.root = root;
    this.baseIndent = baseIndent;
  }

  sort(sortType: Sort): Outline {
    this.root.sort(sortType, 0);
    return this;
  }

  toString(): string {
    return this.root.toString(this.baseIndent);
  }
}

// Mirroring Python split_line exactly
function splitLine(line: string): [string, string] {
  for (let i = 0; i < line.length; i++) {
    if (line[i] !== " " && line[i] !== "\t") {
      return [line.slice(0, i), line.slice(i)];
    }
  }
  return [line, " "];
}

function firstIndentFunc(lines: string[]): string {
  for (const line of lines) {
    const [indent] = splitLine(line);
    if (indent) return indent;
  }
  return "    ";
}

function parentIndexFunc(children: OutlineEntry[], parentLevel: number): number {
  for (let i = children.length - 1; i >= 0; i--) {
    if (children[i].level === parentLevel) return i;
  }
  return -1;
}

function initialiseOutline(text: string): Outline {
  const root = new OutlineEntry("", 0, null);
  const children: OutlineEntry[] = [root];
  const lines = text.split("\n"); // Python split("\n")
  
  const firstIndent = firstIndentFunc(lines);
  
  if (firstIndent.includes(" ") && firstIndent.includes("\t")) {
    throw new Error("Mixed tabs and spaces are not allowed");
  }

  let parentIndex = 0;
  let previousIndent = 0;

  lines.forEach((line, i) => {
    const [blank, content] = splitLine(line);
    const currentIndent = Math.floor(blank.length / firstIndent.length);

    if (currentIndent * firstIndent.length !== blank.length) {
      throw new Error(`Invalid indentation on line ${i}`);
    }

    if (currentIndent > previousIndent) {
      parentIndex = i; // parent_index = i from Python
    } else if (currentIndent < previousIndent) {
      parentIndex = parentIndexFunc(children, currentIndent);
    }
    previousIndent = currentIndent;

    const entry = new OutlineEntry(content, currentIndent + 1, children[parentIndex]);
    children[parentIndex].children.push(entry);
    children.push(entry);
  });

  return new Outline(root, firstIndent);
}

function main() {
  const spaceInput = `
zeta
    beta
    gamma
        lambda
        kappa
        mu
    delta
alpha
    theta
    iota
    epsilon`;

  const tabInput = `
zeta
\tgamma
\t\tmu
\t\tlambda
\t\tkappa
\tdelta
\tbeta
alpha
\ttheta
\tiota
\tepsilon`;

  const o4 = initialiseOutline(spaceInput);
  const ot = initialiseOutline(tabInput);

  console.log(`Given the text containing spaces: ${o4}`);
  console.log(`The ascending sorted text is: ${o4.sort(Sort.ASCENDING)}`);
  console.log(`The descending sorted text is: ${o4.sort(Sort.DESCENDING)}`);

  console.log(`Given the text containing tabs: ${ot}`);
  console.log(`The ascending sorted text is: ${ot.sort(Sort.ASCENDING)}`);
  console.log(`The descending sorted text is: ${ot.sort(Sort.DESCENDING)}`);

  // Error tests
  console.log("Trying to parse the first bad outline:");
  try {
    initialiseOutline(`
alpha
    epsilon
\tiota
    theta
zeta
    beta
    delta
    gamma
    \tkappa
        lambda
        mu`);
  } catch (e) {
    if (e instanceof Error) console.log(`Error: ${e.message}`);
  }

  console.log("Trying to parse the second bad outline:");
  try {
    initialiseOutline(`
zeta
    beta
   gamma
        lambda
         kappa
        mu
    delta
alpha
    theta
    iota
    epsilon`);
  } catch (e) {
    if (e instanceof Error) console.log(`Error: ${e.message}`);
  }
}

main();