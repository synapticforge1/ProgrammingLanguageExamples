// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function makeList(separator: string): string {
  let counter = 1;

  function makeItem(item: string): string {
    return counter++ + separator + item + "\n";
  }

  return makeItem("first") + makeItem("second") + makeItem("third");
}

console.log(makeList(". "));
