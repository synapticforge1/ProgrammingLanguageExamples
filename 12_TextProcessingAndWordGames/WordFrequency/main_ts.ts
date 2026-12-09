const lesMisFile = "rsc/les_mis_135-0.txt";

async function countWords(fname: string): Promise<Map<string, number>> {
  // @ts-ignore
  const text = await Deno.readTextFile(fname);
  // Match all alphanumeric word sequences
  const words = text.toLowerCase().match(/\w+/g) || [];
  
  const counts = new Map<string, number>();
  for (const word of words) {
    counts.set(word, (counts.get(word) || 0) + 1);
  }
  return counts;
}

async function mostCommonWordsInFile(fname: string, n: number) {
  const countsMap = await countWords(fname);
  
  // Convert Map to Array and sort by count (descending)
  const sorted = Array.from(countsMap.entries())
    .sort((a, b) => b[1] - a[1])
    .slice(0, n);

  console.log(`${"WORD".padStart(10)} ${"COUNT".padStart(6)}`);
  for (const [word, count] of sorted) {
    console.log(`${word.padStart(10)} ${count.toString().padStart(6)}`);
  }
}

const input = prompt("How many?: ");
const n = parseInt(input || "0");

if (!isNaN(n)) {
  mostCommonWordsInFile(lesMisFile, n);
}