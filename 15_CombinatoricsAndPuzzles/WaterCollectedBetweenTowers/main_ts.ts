// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fmt = (a: number[]): string => "[" + a.join(", ") + "]";

/**
 * Calculates total water collected between towers
 */
function waterCollected(tower: number[]): number {
  const n = tower.length;
  if (n === 0) return 0;

  const highestLeft = new Array(n).fill(0);
  const highestRight = new Array(n).fill(0);

  // Fill highestLeft
  for (let i = 1; i < n; i++) {
    highestLeft[i] = Math.max(highestLeft[i - 1], tower[i - 1]);
  }

  // Fill highestRight
  for (let i = n - 2; i >= 0; i--) {
    highestRight[i] = Math.max(highestRight[i + 1], tower[i + 1]);
  }

  const waterLevel = tower.map((height, i) => {
    return Math.max(Math.min(highestLeft[i], highestRight[i]) - height, 0);
  });

  const totalWater = waterLevel.reduce((sum, current) => sum + current, 0);

  console.log("highest_left:  ", fmt(highestLeft));
  console.log("highest_right: ", fmt(highestRight));
  console.log("water_level:   ", fmt(waterLevel));
  console.log("tower_level:   ", fmt(tower));
  console.log("total_water:   ", totalWater, "\n");

  return totalWater;
}

// Main Execution
const towers: number[][] = [
  [1, 5, 3, 7, 2],
  [5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
  [2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
  [5, 5, 5, 5],
  [5, 6, 7, 8],
  [8, 7, 7, 6],
  [6, 7, 10, 7, 6],
];

towers.forEach(t => waterCollected(t));