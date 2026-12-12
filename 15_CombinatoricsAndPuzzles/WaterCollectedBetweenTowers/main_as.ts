// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function fmt(a: i32[]): string {
  let s = "[";
  for (let i = 0; i < a.length; i++) {
    if (i > 0) s += ", ";
    s += a[i].toString();
  }
  return s + "]";
}

function waterCollected(tower: i32[]): i32 {
  const n = tower.length;
  const highestLeft = new Array<i32>(n).fill(0);
  const highestRight = new Array<i32>(n).fill(0);
  const waterLevel = new Array<i32>(n).fill(0);

  for (let i = 1; i < n; i++) {
    highestLeft[i] = max(highestLeft[i - 1], tower[i - 1]);
  }
  for (let i = n - 2; i >= 0; i--) {
    highestRight[i] = max(highestRight[i + 1], tower[i + 1]);
  }
  let totalWater: i32 = 0;
  for (let i = 0; i < n; i++) {
    waterLevel[i] = max(min(highestLeft[i], highestRight[i]) - tower[i], 0);
    totalWater += waterLevel[i];
  }

  console.log("highest_left:   " + fmt(highestLeft));
  console.log("highest_right:  " + fmt(highestRight));
  console.log("water_level:    " + fmt(waterLevel));
  console.log("tower_level:    " + fmt(tower));
  console.log("total_water:    " + totalWater.toString() + "\n");
  return totalWater;
}

waterCollected([1, 5, 3, 7, 2]);
waterCollected([5, 3, 7, 2, 6, 4, 5, 9, 1, 2]);
waterCollected([2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1]);
waterCollected([5, 5, 5, 5]);
waterCollected([5, 6, 7, 8]);
waterCollected([8, 7, 7, 6]);
waterCollected([6, 7, 10, 7, 6]);
