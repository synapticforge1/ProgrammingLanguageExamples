// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

dig := [3]string{"00", "01", "10"}
dig1 := [3]string{"", "1", "10"}

Zeckendorf :: struct {
	d_val, d_len: int,
}

new_zeck :: proc(x: string) -> (z: Zeckendorf) {
	q := 1
	i := len(x) - 1
	z.d_len = i / 2
	for ; i >= 0; i -= 1 {
		z.d_val += int(x[i] - '0') * q
		q *= 2
	}
	return
}

// The bits of v from position pos upward, cut to mask
bits_at :: proc(v, pos, mask: int) -> int {
	return (v >> uint(pos)) & mask
}

a :: proc(z: ^Zeckendorf, n: int) {
	for i := n; ; i += 1 {
		if z.d_len < i {
			z.d_len = i
		}
		switch bits_at(z.d_val, i * 2, 3) {
		case 0, 1:
			return
		case 2:
			if bits_at(z.d_val, (i + 1) * 2, 1) != 1 {
				return
			}
			z.d_val += 1 << uint(i * 2 + 1)
			return
		case 3:
			z.d_val &~= 3 << uint(i * 2)
			b(z, (i + 1) * 2)
		}
	}
}

b :: proc(z: ^Zeckendorf, pos: int) {
	if pos == 0 {
		inc(z)
		return
	}
	if bits_at(z.d_val, pos, 1) == 0 {
		z.d_val += 1 << uint(pos)
		a(z, pos / 2)
		if pos > 1 {
			a(z, pos / 2 - 1)
		}
	} else {
		z.d_val &~= 1 << uint(pos)
		b(z, pos + 1)
		b(z, pos - (2 if pos > 1 else 1))
	}
}

c :: proc(z: ^Zeckendorf, pos: int) {
	if bits_at(z.d_val, pos, 1) == 1 {
		z.d_val &~= 1 << uint(pos)
		return
	}
	c(z, pos + 1)
	if pos > 0 {
		b(z, pos - 1)
	} else {
		inc(z)
	}
}

inc :: proc(z: ^Zeckendorf) {
	z.d_val += 1
	a(z, 0)
}

plus_assign :: proc(z1: ^Zeckendorf, z2: Zeckendorf) {
	for gn := 0; gn < (z2.d_len + 1) * 2; gn += 1 {
		if bits_at(z2.d_val, gn, 1) == 1 {
			b(z1, gn)
		}
	}
}

minus_assign :: proc(z1: ^Zeckendorf, z2: Zeckendorf) {
	for gn := 0; gn < (z2.d_len + 1) * 2; gn += 1 {
		if bits_at(z2.d_val, gn, 1) == 1 {
			c(z1, gn)
		}
	}
	for z1.d_len > 0 && bits_at(z1.d_val, z1.d_len * 2, 3) == 0 {
		z1.d_len -= 1
	}
}

times_assign :: proc(z1: ^Zeckendorf, z2: Zeckendorf) {
	na := z2
	nb := z2
	nr: Zeckendorf
	for i := 0; i <= (z1.d_len + 1) * 2; i += 1 {
		if bits_at(z1.d_val, i, 1) > 0 {
			plus_assign(&nr, nb)
		}
		nt := nb
		plus_assign(&nb, na)
		na = nt
	}
	z1^ = nr
}

show :: proc(z: Zeckendorf) {
	if z.d_val == 0 {
		fmt.println("0")
		return
	}
	fmt.print(dig1[bits_at(z.d_val, z.d_len * 2, 3)])
	for i := z.d_len - 1; i >= 0; i -= 1 {
		fmt.print(dig[bits_at(z.d_val, i * 2, 3)])
	}
	fmt.println()
}

main :: proc() {
	fmt.println("Addition:")
	g := new_zeck("10")
	for x in ([?]string{"10", "10", "1001", "1000", "10101"}) {
		plus_assign(&g, new_zeck(x))
		show(g)
	}

	fmt.println("\nSubtraction:")
	g = new_zeck("1000")
	minus_assign(&g, new_zeck("101"))
	show(g)
	g = new_zeck("10101010")
	minus_assign(&g, new_zeck("1010101"))
	show(g)

	fmt.println("\nMultiplication:")
	g = new_zeck("1001")
	times_assign(&g, new_zeck("101"))
	show(g)
	g = new_zeck("101010")
	plus_assign(&g, new_zeck("101"))
	show(g)
}
