// @ts-ignore
if (import.meta.main) {
  const items: (number | string)[] = [1, 2, 3, 'a', 'b', 'c', 2, 3, 4, 'b', 'c', 'd'];
  
  // Deduplicate using a Set
  const unique = [...new Set(items)];
  
  // Option 1: Using join() for a clean "1, 2, 3, a, b" format
  console.log(`[${unique.join(", ")}]`);

  // Option 2: Using JSON.stringify() for a valid JSON format [1,2,3,"a","b"]
  // console.log(JSON.stringify(unique));
}