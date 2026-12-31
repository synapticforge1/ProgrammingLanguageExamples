// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const limit = 1000

fn is_prime(n int) bool {
	if n < 2 {
		return false
	}
	if n % 2 == 0 {
		return n == 2
	}
	if n % 3 == 0 {
		return n == 3
	}
	mut d := 5
	for d * d <= n {
		if n % d == 0 {
			return false
		}
		d += 2
		if n % d == 0 {
			return false
		}
		d += 4
	}
	return true
}

fn eligible_divisors(n int) []int {
	mut divs := []int{}
	if n < 1 {
		return divs
	}
	k := if n % 2 != 0 { 2 } else { 1 }
	mut i := k + 1
	for i * i <= n {
		if n % i == 0 {
			divs << i
			j := n / i
			if j != i {
				divs << j
			}
		}
		i += k
	}
	if divs.len > 1 {
		divs.sort()
	}
	return divs
}

fn join(values []int) string {
	return values.map(it.str()).join(', ')
}

fn main() {
	println('Calmo numbers under 1,000:')
	println('Number  Eligible divisors           Partial sums')
	println('------------------------------------------------')
	for i in 2 .. limit {
		ed := eligible_divisors(i)
		if ed.len == 0 || ed.len % 3 != 0 {
			continue
		}
		mut is_calmo := true
		mut ps := []int{}
		for j := 0; j < ed.len; j += 3 {
			sum := ed[j] + ed[j + 1] + ed[j + 2]
			if !is_prime(sum) {
				is_calmo = false
				break
			}
			ps << sum
		}
		if is_calmo {
			num := i.str()
			println('${' '.repeat(3 - num.len)}${num}     [${join(ed)}]  \t[${join(ps)}]')
		}
	}
}
