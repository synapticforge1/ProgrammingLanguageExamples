// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A stream yields one item at a time.
struct Stream {
	items []string
mut:
	pos int
}

fn (s &Stream) peek() ?string {
	if s.pos < s.items.len {
		return s.items[s.pos]
	}
	return none
}

// N-stream merge: buffer one item per stream, write the smallest, refill from its stream.
fn main() {
	mut streams := [
		Stream{
			items: ['ant', 'cat', 'emu', 'hen']
		},
		Stream{
			items: ['bee', 'cat', 'dog', 'hen', 'owl']
		},
		Stream{
			items: ['ape', 'bat', 'dog', 'fox', 'yak']
		},
	]
	for {
		mut best := -1
		mut best_item := ''
		for i, s in streams {
			h := s.peek() or { continue }
			if best < 0 || h < best_item {
				best = i
				best_item = h
			}
		}
		if best < 0 {
			break
		}
		println(best_item)
		streams[best].pos++
	}
}
