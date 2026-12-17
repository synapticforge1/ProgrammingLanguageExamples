// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no closures over locals, so the inner function is a file-level function and the counter and
// separator live in the outer function's state object, which it modifies through a reference.
class ListState {
  counter: i32 = 1;
  separator: string = "";
}

function makeItem(state: ListState, item: string): string {
  const result = state.counter.toString() + state.separator + item + "\n";
  state.counter += 1;
  return result;
}

function makeList(separator: string): string {
  const state = new ListState();
  state.separator = separator;
  return makeItem(state, "first") + makeItem(state, "second") + makeItem(state, "third");
}

console.log(makeList(". "));
