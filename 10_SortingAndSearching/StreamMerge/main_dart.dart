// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge over lazy iterators: keep one buffered item per stream,
// emit the smallest, then refill from the stream it came from.
Iterable<String> merge(List<Iterable<String>> streams) sync* {
  final its = streams.map((s) => s.iterator).toList();
  final heads = <String?>[for (final it in its) it.moveNext() ? it.current : null];
  while (true) {
    var best = -1;
    for (var i = 0; i < heads.length; i++) {
      final h = heads[i];
      if (h != null && (best < 0 || h.compareTo(heads[best]!) < 0)) best = i;
    }
    if (best < 0) return;
    yield heads[best]!;
    heads[best] = its[best].moveNext() ? its[best].current : null;
  }
}

void main() {
  final merged = merge([
    ['ant', 'cat', 'emu', 'hen'],
    ['bee', 'cat', 'dog', 'hen', 'owl'],
    ['ape', 'bat', 'dog', 'fox', 'yak'],
  ]);
  for (final item in merged) {
    print(item);
  }
}
