// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge over lazy iterators: keep one buffered item per stream,
// emit the smallest, then refill from the stream it came from.
var streams = [
    ["ant", "cat", "emu", "hen"].makeIterator(),
    ["bee", "cat", "dog", "hen", "owl"].makeIterator(),
    ["ape", "bat", "dog", "fox", "yak"].makeIterator(),
]
var heads: [String?] = []
for i in streams.indices { heads.append(streams[i].next()) }

while true {
    var best = -1
    for i in heads.indices {
        if let h = heads[i], best < 0 || h < heads[best]! { best = i }
    }
    if best < 0 { break }
    print(heads[best]!)
    heads[best] = streams[best].next()
}
