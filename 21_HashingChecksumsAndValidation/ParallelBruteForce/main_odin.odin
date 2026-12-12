// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hash is core:crypto/hash (SHA-256); one thread per first letter.
package main

import "core:crypto/hash"
import "core:encoding/hex"
import "core:fmt"
import "core:thread"

hh := [3]string{
	"1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
	"3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
	"74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
}
hd: [3][32]byte

// found[i] is the password for hash i; each slot is written by at most one thread.
found: [3][5]byte
have: [3]bool

bf4 :: proc(t: ^thread.Thread) {
	pw := [5]byte{byte('a' + t.user_index), 'a', 'a', 'a', 'a'}
	digest: [32]byte
	for b in 'a' ..= 'z' {
		pw[1] = byte(b)
		for c in 'a' ..= 'z' {
			pw[2] = byte(c)
			for d in 'a' ..= 'z' {
				pw[3] = byte(d)
				for e in 'a' ..= 'z' {
					pw[4] = byte(e)
					hash.hash_bytes_to_buffer(.SHA256, pw[:], digest[:])
					for m in 0 ..< 3 {
						if digest == hd[m] {
							found[m] = pw
							have[m] = true
						}
					}
				}
			}
		}
	}
}

main :: proc() {
	for h, i in hh {
		b, _ := hex.decode(transmute([]byte)h)
		copy(hd[i][:], b)
		delete(b)
	}
	threads: [26]^thread.Thread
	for i in 0 ..< 26 {
		threads[i] = thread.create(bf4)
		threads[i].user_index = i
		thread.start(threads[i])
	}
	for t in threads {
		thread.join(t)
		thread.destroy(t)
	}
	// Print in the task's hash order, not in the order the threads finish.
	for i in 0 ..< 3 {
		if have[i] {
			fmt.printfln("%s => %s", string(found[i][:]), hh[i])
		}
	}
}
