// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Sort comparison changed from localeCompare to code-point order during the conversion (Rosetta Code ordering).
// Define regex patterns
const R2 = /[ ]{2,}/g;
const R3 = /\s/g;
const R5 = /\d+/g;

// Data for accents and ligatures
const UC_ACCENTED = ["ÀÁÂÃÄÅ", "Ç", "ÈÉÊË", "ÌÍÎÏ", "Ñ", "ÒÓÔÕÖØ", "ÙÚÛÜ", "ÝŸ"];
const LC_ACCENTED = ["àáâãäå", "ç", "èéêë", "ìíîï", "ñ", "òóôõöø", "ùúûü", "ýÿ"];
const UC_NORMAL = "ACEINOUY";
const LC_NORMAL = "aceinouy";

const UC_LIGATURES = "ÆĲŒ";
const LC_LIGATURES = "æĳœ";
const UC_SEPARATED = ["AE", "IJ", "OE"];
const LC_SEPARATED = ["ae", "ij", "oe"];

const MISC_LETTERS = "ßſʒ";
const MISC_REPLACEMENTS = ["ss", "s", "s"];

// Selectors
const selector1 = (s: string) => s.trimStart();
const selector2 = (s: string) => s.replace(R2, " ");
const selector3 = (s: string) => s.replace(R3, " ");
const selector4 = (s: string) => s.toLowerCase();
const selector5 = (s: string) => s.replace(R5, (m) => m.padStart(20, "0"));

const selector6 = (s: string) => {
  const l = s.toLowerCase();
  if (l.startsWith("the ")) return s.slice(4);
  if (l.startsWith("an ")) return s.slice(3);
  if (l.startsWith("a ")) return s.slice(2);
  return s;
};

const selector7 = (s: string) => {
  let result = "";
  for (const char of s) {
    let found = false;
    for (let i = 0; i < UC_ACCENTED.length; i++) {
      if (UC_ACCENTED[i].includes(char)) {
        result += UC_NORMAL[i];
        found = true;
        break;
      }
    }
    if (!found) {
      for (let i = 0; i < LC_ACCENTED.length; i++) {
        if (LC_ACCENTED[i].includes(char)) {
          result += LC_NORMAL[i];
          found = true;
          break;
        }
      }
    }
    if (!found) result += char;
  }
  return result.toLowerCase();
};

const selector8 = (s: string) => {
  let res = s;
  for (let i = 0; i < UC_LIGATURES.length; i++) {
    res = res.replaceAll(UC_LIGATURES[i], UC_SEPARATED[i]);
  }
  for (let i = 0; i < LC_LIGATURES.length; i++) {
    res = res.replaceAll(LC_LIGATURES[i], LC_SEPARATED[i]);
  }
  return res;
};

const selector9 = (s: string) => {
  let res = s;
  for (let i = 0; i < MISC_LETTERS.length; i++) {
    res = res.replaceAll(MISC_LETTERS[i], MISC_REPLACEMENTS[i]);
  }
  return res;
};

// Main execution
console.log("The 9 string lists, sorted 'naturally':\n");

const datasets: [string[], (s: string) => string][] = [
  [["ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"], selector1],
  [["ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"], selector2],
  [["Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\fspaces: 3-1", "Equiv.\vspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"], selector3],
  [["cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"], selector4],
  [["foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"], selector5],
  [["The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda"], selector6],
  [["Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"], selector7],
  [["Ĳ ligatured ij", "no ligature"], selector8],
  [["Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1"], selector9],
];

// Rosetta Code ordering: compare the selected keys by code point (stable sort), not by locale.
const byCodePoint = (x: string, y: string) => (x < y ? -1 : x > y ? 1 : 0);

datasets.forEach(([data, selector], i) => {
  data.sort((a, b) => byCodePoint(selector(a), selector(b)));
  console.log(data.map(s => `'${JSON.stringify(s).replace(/^"|"$/g, '').replace(/\\f/g, '\\u000c')}'`).join("\n") + "\n");
});