// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge over lazy generators: keep one buffered item per stream,
// emit the smallest, then refill from the stream it came from.
function* stream(items: string[]): Generator<string> {
  for (const item of items) yield item;
}

function* merge(streams: Iterator<string>[]): Generator<string> {
  const heads = streams.map((s) => s.next());
  while (true) {
    let best = -1;
    for (let i = 0; i < heads.length; i++) {
      if (heads[i].done) continue;
      if (best < 0 || heads[i].value < heads[best].value) best = i;
    }
    if (best < 0) return;
    yield heads[best].value;
    heads[best] = streams[best].next();
  }
}

const merged = merge([
  stream(["ant", "cat", "emu", "hen"]),
  stream(["bee", "cat", "dog", "hen", "owl"]),
  stream(["ape", "bat", "dog", "fox", "yak"]),
]);
for (const item of merged) console.log(item);
