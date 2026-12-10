// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no regular expressions, so the whitespace and digit selectors are written out as loops.

// Data for accents and ligatures
const UC_ACCENTED: string[] = ["ÀÁÂÃÄÅ", "Ç", "ÈÉÊË", "ÌÍÎÏ", "Ñ", "ÒÓÔÕÖØ", "ÙÚÛÜ", "ÝŸ"];
const LC_ACCENTED: string[] = ["àáâãäå", "ç", "èéêë", "ìíîï", "ñ", "òóôõöø", "ùúûü", "ýÿ"];
const UC_NORMAL: string = "ACEINOUY";
const LC_NORMAL: string = "aceinouy";

const UC_LIGATURES: string = "ÆĲŒ";
const LC_LIGATURES: string = "æĳœ";
const UC_SEPARATED: string[] = ["AE", "IJ", "OE"];
const LC_SEPARATED: string[] = ["ae", "ij", "oe"];

const MISC_LETTERS: string = "ßſʒ";
const MISC_REPLACEMENTS: string[] = ["ss", "s", "s"];

function isSpace(c: i32): bool {
  return c == 32 || (c >= 9 && c <= 13);
}

function isDigit(c: i32): bool {
  return c >= 48 && c <= 57;
}

// Selectors
function selector1(s: string): string {
  let i = 0;
  while (i < s.length && s.charCodeAt(i) == 32) i++;
  return s.substring(i);
}

function selector2(s: string): string {
  let r = "";
  let run = 0;
  for (let i = 0; i < s.length; i++) {
    if (s.charCodeAt(i) == 32) {
      run++;
      continue;
    }
    r += run >= 2 ? " " : " ".repeat(run);
    run = 0;
    r += s.charAt(i);
  }
  r += run >= 2 ? " " : " ".repeat(run);
  return r;
}

function selector3(s: string): string {
  let r = "";
  for (let i = 0; i < s.length; i++) {
    r += isSpace(s.charCodeAt(i)) ? " " : s.charAt(i);
  }
  return r;
}

function selector4(s: string): string {
  return s.toLowerCase();
}

function selector5(s: string): string {
  let r = "";
  let i = 0;
  while (i < s.length) {
    if (isDigit(s.charCodeAt(i))) {
      let j = i;
      while (j < s.length && isDigit(s.charCodeAt(j))) j++;
      r += s.substring(i, j).padStart(20, "0");
      i = j;
    } else {
      r += s.charAt(i);
      i++;
    }
  }
  return r;
}

function selector6(s: string): string {
  const l = s.toLowerCase();
  if (l.startsWith("the ")) return s.substring(4);
  if (l.startsWith("an ")) return s.substring(3);
  if (l.startsWith("a ")) return s.substring(2);
  return s;
}

function selector7(s: string): string {
  let result = "";
  for (let n = 0; n < s.length; n++) {
    const ch = s.charAt(n);
    let found = false;
    for (let i = 0; i < UC_ACCENTED.length; i++) {
      if (UC_ACCENTED[i].includes(ch)) {
        result += UC_NORMAL.charAt(i);
        found = true;
        break;
      }
    }
    if (!found) {
      for (let i = 0; i < LC_ACCENTED.length; i++) {
        if (LC_ACCENTED[i].includes(ch)) {
          result += LC_NORMAL.charAt(i);
          found = true;
          break;
        }
      }
    }
    if (!found) result += ch;
  }
  return result.toLowerCase();
}

function selector8(s: string): string {
  let res = s;
  for (let i = 0; i < UC_LIGATURES.length; i++) {
    res = res.replaceAll(UC_LIGATURES.charAt(i), UC_SEPARATED[i]);
  }
  for (let i = 0; i < LC_LIGATURES.length; i++) {
    res = res.replaceAll(LC_LIGATURES.charAt(i), LC_SEPARATED[i]);
  }
  return res;
}

function selector9(s: string): string {
  let res = s;
  for (let i = 0; i < MISC_LETTERS.length; i++) {
    res = res.replaceAll(MISC_LETTERS.charAt(i), MISC_REPLACEMENTS[i]);
  }
  return res;
}

// closures are limited in AssemblyScript, so a selector is picked by number
function select(which: i32, s: string): string {
  switch (which) {
    case 1: return selector1(s);
    case 2: return selector2(s);
    case 3: return selector3(s);
    case 4: return selector4(s);
    case 5: return selector5(s);
    case 6: return selector6(s);
    case 7: return selector7(s);
    case 8: return selector8(s);
    default: return selector9(s);
  }
}

// show whitespace controls as escapes
function show(s: string): string {
  return s
    .replaceAll("\t", "\\t")
    .replaceAll("\n", "\\n")
    .replaceAll("\x0b", "\\u000b")
    .replaceAll("\x0c", "\\u000c")
    .replaceAll("\r", "\\r");
}

// Rosetta Code ordering: compare the selected keys by code point, stable (insertion sort)
function naturalSort(data: string[], which: i32): string[] {
  const keys = new Array<string>();
  for (let i = 0; i < data.length; i++) keys.push(select(which, data[i]));
  for (let i = 1; i < data.length; i++) {
    const k = keys[i];
    const d = data[i];
    let j = i;
    while (j > 0 && keys[j - 1] > k) {
      keys[j] = keys[j - 1];
      data[j] = data[j - 1];
      j--;
    }
    keys[j] = k;
    data[j] = d;
  }
  return data;
}

// Main execution
console.log("The 9 string lists, sorted 'naturally':\n");

const datasets: string[][] = [
  ["ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"],
  ["ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"],
  ["Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\x0cspaces: 3-1", "Equiv.\x0bspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"],
  ["cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"],
  ["foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"],
  ["The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda"],
  ["Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"],
  ["Ĳ ligatured ij", "no ligature"],
  ["Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1"],
];

for (let i = 0; i < datasets.length; i++) {
  if (i > 0) console.log("");
  const sorted = naturalSort(datasets[i], i + 1);
  for (let j = 0; j < sorted.length; j++) {
    console.log("'" + (i == 2 ? show(sorted[j]) : sorted[j]) + "'");
  }
}
