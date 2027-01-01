// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D75): verify feeds stdin.txt, so all of stdin is read at once and split into lines (one read returned only the first chunk), and the prompt is written without a trailing newline like Python's input(); end of input also ends the loop.
// Changed (D92): Node's standard library replaces Deno's.
// Changed (D99): the expression may hold only names, digits, & | ^ ~ ! and parentheses. It is checked before new Function runs it, because that runs any code in its text; every name is a parameter, so it reaches nothing outside.
import process from "node:process";
import { text } from "node:stream/consumers";

/**
 * Generates the Cartesian product of an array with itself.
 * Equivalent to Python's itertools.product(range(2), repeat=len(names))
 */
function* product(repeat: number): Generator<number[]> {
  const total = 1 << repeat;
  for (let i = 0; i < total; i++) {
    const row = [];
    for (let j = repeat - 1; j >= 0; j--) {
      row.push((i >> j) & 1);
    }
    yield row;
  }
}

// piped stdin arrives in one chunk, so read it whole and take one line per prompt
const lines = (await text(process.stdin)).split(/\r?\n/);
let next = 0;
while (true) {
  process.stdout.write("\nBoolean expression: ");
  const bexp = (lines[next++] ?? "").trim();
  if (!bexp) {
    console.log("\nThank you");
    break;
  }

  if (!/^[\w\s&|^~!()]+$/.test(bexp)) {
    console.log(`\nNot a boolean expression: ${bexp}`);
    continue;
  }

  // Extract unique variable names using Regex (Matches alphanumeric words)
  const names = Array.from(new Set(bexp.match(/[a-zA-Z_]\w*/g) || []))
    .filter((name) => !["true", "false"].includes(name.toLowerCase()));

  console.log(`\n${names.join(" ")} : ${bexp}`);

  for (const values of product(names.length)) {
    // Create an execution context by mapping names to values
    const context = names.reduce((acc, name, i) => {
      acc[name] = !!values[i];
      return acc;
    }, {} as Record<string, boolean>);

    try {
      // Use Function constructor for a safer scope than raw eval
      const fn = new Function(...names, `return ${bexp}`);
      const result = fn(...Object.values(context));
      
      // Change: values.join(" ") stays the same, but result is printed directly 
      // instead of using a ternary (result ? 1 : 0)
      console.log(`${values.join(" ")} : ${result}`);
    } catch (e) {
      if (e instanceof Error) {
        console.log(`Error evaluating expression: ${e.message}`);
      }
      break;
    }
  }
}
