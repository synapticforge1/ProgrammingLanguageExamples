---
[dependencies]
---
// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Not derived from the Rosetta Code Rust solution: the file previously here solved a different task (bearing deltas); replaced by a heap-based N-stream merge, pending the owner's decision. See ATTRIBUTION.md.
use std::collections::BinaryHeap;
use std::cmp::Reverse;

// N-stream merge: keep one buffered item per stream in a min-heap, write the smallest,
// then refill from the stream it came from. Streams are lazy iterators.
fn merge<'a>(mut streams: Vec<Box<dyn Iterator<Item = &'a str> + 'a>>) -> Vec<&'a str> {
    let mut heap = BinaryHeap::new();
    for (i, s) in streams.iter_mut().enumerate() {
        if let Some(item) = s.next() {
            heap.push(Reverse((item, i)));
        }
    }
    let mut out = Vec::new();
    while let Some(Reverse((item, i))) = heap.pop() {
        out.push(item);
        if let Some(next) = streams[i].next() {
            heap.push(Reverse((next, i)));
        }
    }
    out
}

fn main() {
    let a = ["ant", "cat", "emu", "hen"];
    let b = ["bee", "cat", "dog", "hen", "owl"];
    let c = ["ape", "bat", "dog", "fox", "yak"];
    let streams: Vec<Box<dyn Iterator<Item = &str>>> = vec![
        Box::new(a.into_iter()),
        Box::new(b.into_iter()),
        Box::new(c.into_iter()),
    ];
    for item in merge(streams) {
        println!("{}", item);
    }
}
