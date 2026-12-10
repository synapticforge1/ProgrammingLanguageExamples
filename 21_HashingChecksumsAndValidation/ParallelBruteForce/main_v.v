// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import crypto.sha256
import encoding.hex

const hashes = [
	'1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad',
	'3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b',
	'74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f',
]

// brute tries every password that starts with `first` and returns, per hash, the password found (or empty).
fn brute(first u8, targets [][]u8) []string {
	mut found := []string{len: targets.len}
	mut p := [u8(first), u8(97), u8(97), u8(97), u8(97)]
	for x1 in 97 .. 123 {
		p[1] = u8(x1)
		for x2 in 97 .. 123 {
			p[2] = u8(x2)
			for x3 in 97 .. 123 {
				p[3] = u8(x3)
				for x4 in 97 .. 123 {
					p[4] = u8(x4)
					d := sha256.sum256(p)
					for i, t in targets {
						if d[..] == t {
							found[i] = p.bytestr()
						}
					}
				}
			}
		}
	}
	return found
}

fn main() {
	mut targets := [][]u8{}
	for h in hashes {
		targets << hex.decode(h) or { panic(err) }
	}
	mut threads := []thread []string{}
	for c in 0 .. 26 {
		threads << spawn brute(u8(97 + c), targets)
	}
	results := threads.wait()
	// Print in the task's hash order, not in the order the threads finish.
	for i, h in hashes {
		for r in results {
			if r[i] != '' {
				println('${r[i]} => ${h}')
			}
		}
	}
}
