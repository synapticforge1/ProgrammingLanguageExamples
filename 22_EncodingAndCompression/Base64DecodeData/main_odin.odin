// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Transliterated from main_go.go (Rosetta Code has no Odin solution); decoding comes from core:encoding/base64. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:encoding/base64"
import "core:fmt"

main :: proc() {
	encoded := "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g="
	decoded, _ := base64.decode(encoded)
	defer delete(decoded)
	fmt.println(string(decoded))
}
