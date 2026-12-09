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

while (true) {
  const buf = new Uint8Array(1024);
  console.log("\nBoolean expression: ");
  const n = await Deno.stdin.read(buf);
  if (n === null) break;

  const bexp = new TextDecoder().decode(buf.subarray(0, n)).trim();
  if (!bexp) {
    console.log("\nThank you");
    break;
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
