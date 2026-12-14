// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math/big"
)

func show(label string, value interface{}) {
	fmt.Printf("%-24s %v\n", label, value)
}

func main() {
	var n, e, d, bb, ptn, etn, dtn big.Int
	pt := "Rosetta Code!"
	show("message", pt)
	show("hex data", fmt.Sprintf("b'%x'", pt))

	// a key set big enough to hold 16 bytes of plain text in
	// a single block (to simplify the example) and also big enough
	// to demonstrate efficiency of modular exponentiation.
	n.SetString("9516311845790656153499716760847001433441357", 10)
	e.SetString("65537", 10)
	d.SetString("5617843187844953170308463622230283376298685", 10)

	// convert plain text to a number
	for _, b := range []byte(pt) {
		ptn.Or(ptn.Lsh(&ptn, 8), bb.SetInt64(int64(b)))
	}
	if ptn.Cmp(&n) >= 0 {
		fmt.Println("Plain text message too long")
		return
	}
	show("plain text integer", &ptn)

	// encode a single number
	etn.Exp(&ptn, &e, &n)
	show("encrypted text integer", &etn)

	// decode a single number
	dtn.Exp(&etn, &d, &n)
	show("decrypted text integer", &dtn)

	// convert number to text
	var db [16]byte
	dx := 16
	bff := big.NewInt(0xff)
	for dtn.BitLen() > 0 {
		dx--
		db[dx] = byte(bb.And(&dtn, bff).Int64())
		dtn.Rsh(&dtn, 8)
	}
	show("message", string(db[dx:]))
}
