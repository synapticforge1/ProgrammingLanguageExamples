// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge: keep one buffered item per stream, emit the smallest, then refill from that stream.
// AssemblyScript has no generators, so a stream is an array with a read position.
function merge(streams: string[][]): void {
  const pos: i32[] = [];
  for (let i = 0; i < streams.length; i++) pos.push(0);
  while (true) {
    let best = -1;
    for (let i = 0; i < streams.length; i++) {
      if (pos[i] >= streams[i].length) continue;
      if (best < 0 || streams[i][pos[i]] < streams[best][pos[best]]) best = i;
    }
    if (best < 0) return;
    console.log(streams[best][pos[best]]);
    pos[best] = pos[best] + 1;
  }
}

merge([
  ["ant", "cat", "emu", "hen"],
  ["bee", "cat", "dog", "hen", "owl"],
  ["ape", "bat", "dog", "fox", "yak"],
]);
