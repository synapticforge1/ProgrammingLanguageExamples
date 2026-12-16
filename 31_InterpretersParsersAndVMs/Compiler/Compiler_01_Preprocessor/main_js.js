// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by argv[1], else input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
const fs = require("fs");

const MAX_INCLUDE_DEPTH = 5;
const constants = new Map(); // name -> text
const macros = new Map(); // name -> { params, expr }
let out = "";

const isWord = (c) => /[A-Za-z0-9_]/.test(c);
const isIdentStart = (c) => /[A-Za-z_]/.test(c);
const isParamChar = (c) => /[A-Za-z0-9_., \t]/.test(c);

function fail(message) {
  process.stderr.write(message + "\n");
  process.exit(1);
}

// #include "file" -> file name, or null
function matchInclude(line) {
  const m = /^#include[ \t]+"([_a-zA-Z][_a-zA-Z0-9.]*)"[ \t]*$/.exec(line);
  return m ? m[1] : null;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> {name, params, expr}, or null
function matchDefine(line) {
  const m = /^#define[ \t]+([_a-zA-Z][_a-zA-Z0-9]*)(?:\(([_a-zA-Z0-9., \t]*)\))? +(.*)$/.exec(line);
  return m ? { name: m[1], params: m[2], expr: m[3] } : null;
}

function parseParameters(params) {
  return params.split(",").map((p) => p.trim());
}

// Replaces whole words with f(word) where f returns a string, or null to keep the word.
function mapWords(text, f) {
  let res = "";
  for (let i = 0; i < text.length; ) {
    if (isWord(text[i])) {
      let j = i;
      while (j < text.length && isWord(text[j])) j++;
      const w = text.slice(i, j);
      const r = f(w);
      res += r === null ? w : r;
      i = j;
    } else {
      res += text[i++];
    }
  }
  return res;
}

function expandCall(name, paramText, original) {
  const args = parseParameters(paramText);
  const m = macros.get(name);
  if (!m || args.length !== m.params.length) return original;
  const body = mapWords(m.expr, (w) => {
    const k = m.params.lastIndexOf(w);
    return k >= 0 ? args[k] : null;
  });
  return mapWords(body, (w) => (constants.has(w) ? constants.get(w) : null));
}

function expandLiteral(text) {
  let res = "";
  for (let i = 0; i < text.length; ) {
    if (text[i] === "#") {
      let j = i + 1;
      if (j < text.length && isIdentStart(text[j])) {
        while (j < text.length && isWord(text[j])) j++;
        const name = text.slice(i + 1, j);
        if (text[j] === "(") {
          const b = ++j;
          while (j < text.length && isParamChar(text[j])) j++;
          if (text[j] === ")" && text[j + 1] === "#") {
            res += expandCall(name, text.slice(b, j), text.slice(i, j + 2));
            i = j + 2;
            continue;
          }
        }
      }
      res += "#";
      i++;
    } else {
      res += text[i++];
    }
  }
  return res;
}

function preprocess(source, depth) {
  const lines = source.split("\n");
  if (lines[lines.length - 1] === "") lines.pop();
  const endsWithNewline = source.endsWith("\n");
  lines.forEach((line, n) => {
    const inc = matchInclude(line);
    if (inc !== null) {
      if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached");
      preprocess(fs.readFileSync(inc, "utf8"), depth + 1);
      return;
    }
    const def = matchDefine(line);
    if (def !== null) {
      if (def.params === undefined) {
        if (constants.has(def.name)) fail(`illegal constant redefinition '${def.name}'`);
        constants.set(def.name, def.expr);
      } else {
        if (macros.has(def.name)) fail(`illegal macro redefinition '${def.name}'`);
        macros.set(def.name, { params: parseParameters(def.params), expr: def.expr });
      }
      return;
    }
    out += expandLiteral(line) + (n < lines.length - 1 || endsWithNewline ? "\n" : "");
  });
}

const infile = process.argv[2] || "input.txt";
preprocess(fs.readFileSync(infile, "utf8"), 0);
process.stdout.write(out);
