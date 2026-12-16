// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (the Rosetta Code JavaScript solution rewrites the text for the JS engine and prints a different result format, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from argv[2] when given, otherwise input.txt; an exception replaces C's longjmp.
const fs = require("fs");

class Failed extends Error {}

let src = ""; // the statement being checked
let pos = 0;  // current position in it

const ch = (i) => (i < src.length ? src[i] : "\0");
const isSpace = (c) => c === " " || (c >= "\t" && c <= "\r");
const isDigit = (c) => c >= "0" && c <= "9";
const isAlpha = (c) => (c >= "a" && c <= "z") || (c >= "A" && c <= "Z");
const isAlnum = (c) => isDigit(c) || isAlpha(c);

function at(c) {
  if (ch(pos) === c) { pos++; return true; }
  return false;
}

function test(s) {
  return src.startsWith(s, pos) && !isAlnum(ch(pos + s.length)) && ch(pos + s.length) !== "_";
}

function is(s) {
  if (test(s)) { pos += s.length; return true; }
  return false;
}

function error(message) {
  process.stdout.write("false  " + src + "\n" + " ".repeat(pos + 7) + "^ " + message + "\n");
  throw new Failed();
}

function skipSpace() { while (isSpace(ch(pos))) pos++; }

function expr(level) {
  skipSpace();
  if (at("(")) {
    expr(0);
    if (!at(")")) error("missing close paren");
  } else if (level <= 4 && is("not")) {
    expr(6);
  } else if (test("or") || test("and") || test("not")) {
    error("expected a primary, found an operator");
  } else if (isDigit(ch(pos))) {
    while (isDigit(ch(pos))) pos++;
  } else if (isAlpha(ch(pos))) {
    while (isAlnum(ch(pos)) || ch(pos) === "_") pos++;
  } else {
    error("expected a primary");
  }

  for (;;) { // then look for zero or more valid following operators
    skipSpace();
    if (level <= 2 && is("or")) expr(3);
    else if (level <= 3 && is("and")) expr(4);
    else if (level <= 4 && (at("=") || at("<"))) expr(5);
    else if (level === 5 && (ch(pos) === "=" || ch(pos) === "<")) error("non-associative");
    else if (level <= 6 && (at("+") || at("-"))) expr(7);
    else if (level <= 7 && (at("*") || at("/"))) expr(8);
    else break;
  }
}

function parse(source) {
  src = source;
  pos = 0;
  try {
    expr(0);
    if (pos < src.length) error("unexpected character following valid parse");
    process.stdout.write(" true  " + src + "\n");
  } catch (e) {
    if (!(e instanceof Failed)) throw e;
  }
}

const path = process.argv.length > 2 ? process.argv[2] : "input.txt";
for (const raw of fs.readFileSync(path, "utf8").split("\n")) {
  const line = raw.replace(/\r$/, "");
  if (line.length > 0) parse(line);
}
