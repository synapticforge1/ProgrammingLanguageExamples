#! deno run
const olympicMedals: Record<string, [number, number, number]> = {};
olympicMedals["United States"] = [1072, 859, 749];
olympicMedals["Soviet Union"] = [473, 376, 355];
olympicMedals["Great Britain"] = [246, 276, 284];
olympicMedals["Germany"] = [252, 260, 270];

for (const [country, medals] of Object.entries(olympicMedals)) {
    console.log(`${country} has had ${medals[0]} gold medals, ${medals[1]} silver medals, and ${medals[2]} bronze medals`);
}


