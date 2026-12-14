// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// core:math/big does the big-number work (modular exponentiation by square-and-multiply with big.int_mulmod).
package main

import "core:fmt"
import "core:math/big"
import "core:strings"

show :: proc(label: string, value: string) {
	fmt.printf("%-24s %s\n", label, value)
}

powmod :: proc(res, base, exp, mod: ^big.Int) {
	b, ex := &big.Int{}, &big.Int{}
	defer big.destroy(b, ex)
	big.int_set_from_integer(res, 1)
	big.int_mod(b, base, mod)
	big.int_copy(ex, exp)
	for {
		zero, _ := big.is_zero(ex)
		if zero do break
		odd, _ := big.int_bitfield_extract_single(ex, 0)
		if odd == 1 do big.int_mulmod(res, res, b, mod)
		big.int_mulmod(b, b, b, mod)
		big.int_shr(ex, ex, 1)
	}
}

main :: proc() {
	n, e, d, plain, enc, dec := &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}, &big.Int{}
	defer big.destroy(n, e, d, plain, enc, dec)
	big.int_atoi(n, "9516311845790656153499716760847001433441357", 10) // p*q = modulus
	big.int_atoi(e, "65537", 10)
	big.int_atoi(d, "5617843187844953170308463622230283376298685", 10)

	message := "Rosetta Code!"
	show("message", message)

	hex := strings.builder_make()
	defer strings.builder_destroy(&hex)
	for c in transmute([]u8)message {
		fmt.sbprintf(&hex, "%02x", c)
	}
	hs := strings.to_string(hex)
	show("hex data", fmt.tprintf("b'%s'", hs))

	big.int_atoi(plain, hs, 16)
	ps, _ := big.int_itoa_string(plain, 10)
	defer delete(ps)
	show("plain text integer", ps)
	if c, _ := big.int_compare(plain, n); c > 0 {
		fmt.println("plain text too large for key")
		return
	}

	powmod(enc, plain, e, n)
	es, _ := big.int_itoa_string(enc, 10)
	defer delete(es)
	show("encrypted text integer", es)

	powmod(dec, enc, d, n)
	ds, _ := big.int_itoa_string(dec, 10)
	defer delete(ds)
	show("decrypted text integer", ds)

	dh, _ := big.int_itoa_string(dec, 16)
	defer delete(dh)
	if len(dh) % 2 == 1 {
		dh = fmt.tprintf("0%s", dh)
	}
	out := make([]u8, len(dh) / 2)
	defer delete(out)
	for i in 0 ..< len(out) {
		v: u8
		for j in 0 ..< 2 {
			ch := dh[2*i + j]
			x: u8
			switch {
			case ch >= '0' && ch <= '9': x = ch - '0'
			case ch >= 'a' && ch <= 'f': x = ch - 'a' + 10
			case ch >= 'A' && ch <= 'F': x = ch - 'A' + 10
			}
			v = v * 16 + x
		}
		out[i] = v
	}
	show("message", string(out))
}
