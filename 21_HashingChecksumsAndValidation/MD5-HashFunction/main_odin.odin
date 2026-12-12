// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hash comes from the standard library (core:crypto/legacy/md5).
package main

import "core:fmt"
import "core:crypto/legacy/md5"

main :: proc() {
	msg := "Hello, World!"
	digest: [md5.DIGEST_SIZE]byte
	ctx: md5.Context
	md5.init(&ctx)
	md5.update(&ctx, transmute([]byte)msg)
	md5.final(&ctx, digest[:])

	fmt.printfln("Original Text: %s", msg)
	fmt.printf("MD5 Hash:      ")
	for b in digest {
		fmt.printf("%02x", b)
	}
	fmt.println()
}
