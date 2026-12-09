#! deno run
const olympicMedals: Record<string, [number, number, number]> = {};
olympicMedals["United States"] = [1072, 859, 749];
olympicMedals["Soviet Union"] = [473, 376, 355];
olympicMedals["Great Britain"] = [246, 276, 284];
olympicMedals["Germany"] = [252, 260, 270];

console.log(olympicMedals);


