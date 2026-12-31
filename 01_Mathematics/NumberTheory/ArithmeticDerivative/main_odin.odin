// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// writes the prime factors of n (ascending, with repeats) into f and returns how many
prime_factors :: proc(n0: u64, f: ^[80]u64) -> int {
	n := n0
	count := 0
	if n < 2 {
		return 0
	}
	inc := [8]u64{4, 2, 4, 2, 4, 6, 2, 6}
	for n % 2 == 0 {
		f[count] = 2
		count += 1
		n /= 2
	}
	for n % 3 == 0 {
		f[count] = 3
		count += 1
		n /= 3
	}
	for n % 5 == 0 {
		f[count] = 5
		count += 1
		n /= 5
	}
	k: u64 = 7
	i := 0
	for k * k <= n {
		if n % k == 0 {
			f[count] = k
			count += 1
			n /= k
		} else {
			k += inc[i]
			i = (i + 1) % 8
		}
	}
	if n > 1 {
		f[count] = n
		count += 1
	}
	return count
}

D :: proc(n: f64) -> f64 {
	if n < 0 {
		return -D(-n)
	}
	if n < 2 {
		return 0
	}
	f: [80]u64
	length := 0
	if n < 1e19 {
		length = prime_factors(u64(n), &f)
	} else {
		g := u64(n / 100)
		length = prime_factors(g, &f)
		f[length] = 2
		f[length + 1] = 2
		f[length + 2] = 5
		f[length + 3] = 5
		length += 4
	}
	if length == 1 {
		return 1
	}
	if length == 2 {
		return f64(f[0] + f[1])
	}
	first := f64(f[0])
	d := n / first
	return D(d) * first + d
}

main :: proc() {
	ad: [200]i64
	for n in -99 ..= 100 {
		ad[n + 99] = i64(D(f64(n)))
	}
	for n in 0 ..< 200 {
		fmt.printf("%4d ", ad[n])
		if (n + 1) % 10 == 0 {
			fmt.println()
		}
	}
	fmt.println()
	pow: f64 = 1
	for m in 1 ..= 20 {
		pow *= 10
		fmt.printf("D(10^%2d) / 7 = %.0f\n", m, D(pow) / 7)
	}
}
