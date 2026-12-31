// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
module main

type Fn = fn (f64) f64

fn quad_left(f Fn, a f64, b f64, n int) f64 {
	h := (b - a) / f64(n)
	mut sum := 0.0
	for i in 0 .. n {
		sum += f(a + f64(i) * h)
	}
	return sum * h
}

fn quad_right(f Fn, a f64, b f64, n int) f64 {
	h := (b - a) / f64(n)
	mut sum := 0.0
	for i in 1 .. n + 1 {
		sum += f(a + f64(i) * h)
	}
	return sum * h
}

fn quad_midpoint(f Fn, a f64, b f64, n int) f64 {
	h := (b - a) / f64(n)
	mut sum := 0.0
	for i in 0 .. n {
		sum += f(a + (f64(i) + 0.5) * h)
	}
	return sum * h
}

fn quad_trapezium(f Fn, a f64, b f64, n int) f64 {
	h := (b - a) / f64(n)
	mut sum := 0.5 * (f(a) + f(b))
	for i in 1 .. n {
		sum += f(a + f64(i) * h)
	}
	return sum * h
}

// Composite Simpson, following the task's pseudocode verbatim.
fn quad_simpson_composite(f Fn, a f64, b f64, n int) f64 {
	h := (b - a) / f64(n)
	mut sum1 := f(a + h / 2.0)
	mut sum2 := 0.0
	for i in 1 .. n {
		sum1 += f(a + f64(i) * h + h / 2.0)
		sum2 += f(a + f64(i) * h)
	}
	return (h / 6.0) * (f(a) + f(b) + 4.0 * sum1 + 2.0 * sum2)
}

struct Case {
	name string
	f    Fn
	a    f64
	b    f64
	n    int
}

fn main() {
	cases := [
		Case{'cube', fn (x f64) f64 {
			return x * x * x
		}, 0.0, 1.0, 100},
		Case{'reciprocal', fn (x f64) f64 {
			return 1.0 / x
		}, 1.0, 100.0, 1000},
		Case{'identity', fn (x f64) f64 {
			return x
		}, 0.0, 5000.0, 5000000},
		Case{'identity', fn (x f64) f64 {
			return x
		}, 0.0, 6000.0, 6000000},
	]
	methods := ['leftRect', 'midRect', 'rightRect', 'trapezium', 'simpson']
	for c in cases {
		results := [
			quad_left(c.f, c.a, c.b, c.n),
			quad_midpoint(c.f, c.a, c.b, c.n),
			quad_right(c.f, c.a, c.b, c.n),
			quad_trapezium(c.f, c.a, c.b, c.n),
			quad_simpson_composite(c.f, c.a, c.b, c.n),
		]
		for note in ['steps', 'steps and fractions'] {
			for i, r in results {
				println('${c.name} integrated using ${methods[i]}')
				println('  from ${c.a:.1f} to ${c.b:.1f} (${c.n} ${note}) = ${r:.7f}')
			}
		}
	}
}
