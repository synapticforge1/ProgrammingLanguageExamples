// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): strings print in single quotes, matching main_py.py (they printed without quotes).
// Changed (D92): main runs directly; import.meta.main needs Node 24.
const items: (number | string)[] = [1, 2, 3, 'a', 'b', 'c', 2, 3, 4, 'b', 'c', 'd'];
  
// Deduplicate using a Set
const unique = [...new Set(items)];
  
// Option 1: Using join() for a clean "1, 2, 3, 'a', 'b'" format
console.log(`[${unique.map(x => typeof x === "string" ? `'${x}'` : x).join(", ")}]`);

// Option 2: Using JSON.stringify() for a valid JSON format [1,2,3,"a","b"]
// console.log(JSON.stringify(unique));
