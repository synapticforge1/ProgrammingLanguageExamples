// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
// A parsed value: a list (items), a string (text) or a number (text holds its printed form).
class Sexp {
  isList: bool = false;
  isNum: bool = false;
  text: string = "";
  items: Sexp[] = [];
}

function isSpace(c: i32): bool {
  return c == 32 || (c >= 9 && c <= 13);
}

function isDigit(c: i32): bool {
  return c >= 48 && c <= 57;
}

// -?\d+(\.\d+)?
function isNumber(t: string): bool {
  let i = 0;
  const n = t.length;
  if (i < n && t.charCodeAt(i) == 45) i++;
  const d0 = i;
  while (i < n && isDigit(t.charCodeAt(i))) i++;
  if (i == d0) return false;
  if (i == n) return true;
  if (t.charCodeAt(i) != 46) return false;
  i++;
  const d1 = i;
  while (i < n && isDigit(t.charCodeAt(i))) i++;
  return i > d1 && i == n;
}

function parseSexp(s: string): Sexp {
  const stack: Sexp[] = [];
  let cur = new Sexp();
  cur.isList = true;
  let i = 0;
  const n = s.length;
  while (i < n) {
    const c = s.charCodeAt(i);
    const close = c == 34 ? s.indexOf('"', i + 1) : -1;
    if (isSpace(c)) {
      i++;
    } else if (c == 40) { // (
      stack.push(cur);
      cur = new Sexp();
      cur.isList = true;
      i++;
    } else if (c == 41) { // )
      assert(stack.length > 0, "Trouble with nesting of brackets");
      const tmpout = cur;
      cur = stack.pop();
      cur.items.push(tmpout);
      i++;
    } else if (close >= 0) {
      const e = new Sexp();
      e.text = s.substring(i + 1, close);
      cur.items.push(e);
      i = close + 1;
    } else {
      let j = i;
      while (j < n && !isSpace(s.charCodeAt(j)) && s.charCodeAt(j) != 40 && s.charCodeAt(j) != 41) j++;
      const tok = s.substring(i, j);
      const e = new Sexp();
      if (isNumber(tok)) {
        const v = parseFloat(tok);
        e.isNum = true;
        e.text = v == <f64>(<i64>v) ? (<i64>v).toString() : v.toString();
      } else {
        e.text = tok;
      }
      cur.items.push(e);
      i = j;
    }
  }
  assert(stack.length == 0, "Trouble with nesting of brackets");
  return cur.items[0];
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
function reprSexp(e: Sexp): string {
  if (e.isList) {
    let r = "[";
    for (let k = 0; k < e.items.length; k++) {
      if (k > 0) r += ", ";
      r += reprSexp(e.items[k]);
    }
    return r + "]";
  }
  return e.isNum ? e.text : "'" + e.text + "'";
}

function printSexp(e: Sexp): string {
  if (e.isList) {
    let r = "(";
    for (let k = 0; k < e.items.length; k++) {
      if (k > 0) r += " ";
      r += printSexp(e.items[k]);
    }
    return r + ")";
  }
  if (!e.isNum) {
    for (let k = 0; k < e.text.length; k++) {
      const c = e.text.charCodeAt(k);
      if (isSpace(c) || c == 40 || c == 41) return '"' + e.text + '"';
    }
  }
  return e.text;
}

const sexp = ' ( ( data "quoted data" 123 4.5)\n         (data (123 (4.5) "(more" "data)")))';

console.log("Input S-expression: '" + sexp.replaceAll("\n", "\\n") + "'");
const parsed = parseSexp(sexp);
console.log("\nParsed to Python: " + reprSexp(parsed));
console.log("\nThen back to: '" + printSexp(parsed) + "'");
