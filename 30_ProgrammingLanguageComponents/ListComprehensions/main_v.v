// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's V page has no list-comprehension syntax to copy (V has none): Triples1 is its nested-loop form with a guard,
// Triples2 is its set-builder-style helper, and Triples3 filters a product.
struct Triple {
	a int
	b int
	c int
}

fn triples_loop(n int) []Triple {
	mut triples := []Triple{}
	for a in 1 .. n + 1 {
		for b in a .. n + 1 {
			for c in b .. n + 1 {
				if a * a + b * b == c * c {
					triples << Triple{a, b, c}
				}
			}
		}
	}
	return triples
}

// set-builder style: { (a, b, c) | 1 <= a <= b <= c <= n, c^2 = a^2 + b^2 }
fn triples_builder(n int) []Triple {
	mut triples := []Triple{}
	for a in 1 .. n + 1 {
		for b in a .. n + 1 {
			c2 := a * a + b * b
			for c in b .. n + 1 {
				if c * c == c2 {
					triples << Triple{a, b, c}
				}
			}
		}
	}
	return triples
}

fn show(label string, ts []Triple) {
	println('${label}: [' + ts.map('(${it.a}, ${it.b}, ${it.c})').join(', ') + ']')
}

fn main() {
	n := 20
	show('Triples1', triples_loop(n))
	show('Triples2', triples_builder(n))
	mut all := []Triple{}
	for a in 1 .. n + 1 {
		for b in 1 .. n + 1 {
			for c in 1 .. n + 1 {
				all << Triple{a, b, c}
			}
		}
	}
	show('Triples3', all.filter(it.a * it.a + it.b * it.b == it.c * it.c && it.a <= it.b && it.b <= it.c))
}
