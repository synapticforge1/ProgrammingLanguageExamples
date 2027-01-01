// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";

const scriptDir = dirname(fileURLToPath(import.meta.url));
const dicoPath = join(scriptDir, "rsc", "unixdict.txt");

async function loadAndBuildMap(path: string) {
  let data = ""; // Initialize to fix ts(2454)
  try {
    data = await readFile(path, "utf8");
  } catch (_err) {
    console.error(`Error: Could not read file at ${path}`);
    process.exit(1);
  }

  const words = data.split("\n")
    .map((w: string) => w.trim().toLowerCase())
    .filter((w: string) => w.length > 0);
  
  const adjMap: [string, number[]][] = words.map(w => [w, []]);
  const buckets: Map<string, number[]> = new Map();

  words.forEach((word, i) => {
    for (let j = 0; j < word.length; j++) {
      const pattern = word.slice(0, j) + "_" + word.slice(j + 1);
      if (!buckets.has(pattern)) buckets.set(pattern, []);
      buckets.get(pattern)!.push(i);
    }
  });

  for (const neighbors of buckets.values()) {
    for (const i of neighbors) {
      for (const j of neighbors) {
        if (i !== j) adjMap[i][1].push(j);
      }
    }
  }
  return adjMap;
}

function findPath(map: [string, number[]][], start: string, end: string): string {
  const wordList = map.map(item => item[0]);
  const startIdx = wordList.indexOf(start);
  const endIdx = wordList.indexOf(end);

  if (startIdx === -1) return `Word '${start}' not in dictionary.`;
  if (endIdx === -1) return `Word '${end}' not in dictionary.`;

  const queue = [startIdx];
  const visited = new Map<number, number>([[startIdx, -1]]);

  while (queue.length > 0) {
    const curr = queue.shift()!;
    for (const neighbor of map[curr][1]) {
      if (!visited.has(neighbor)) {
        visited.set(neighbor, curr);
        if (neighbor === endIdx) {
          const path = [];
          let temp: number | undefined = neighbor;
          while (temp !== -1 && temp !== undefined) {
            path.unshift(map[temp][0]);
            temp = visited.get(temp);
          }
          return path.join(" -> ");
        }
        queue.push(neighbor);
      }
    }
  }
  return `${start} can not be turned into ${end}`;
}

// Main Execution
const wordMap = await loadAndBuildMap(dicoPath);

const tests = ['boy man', 'girl lady', 'john jane', 'alien drool', 'child adult'];
for (const test of tests) {
  const [w1, w2] = test.split(" ");
  console.log(findPath(wordMap, w1, w2));
}