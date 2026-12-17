// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The Rec value pairs the function with itself, so fib has no name of its own; a negative n gives None.
struct Rec {
	f fn (&Rec, int) int
}

fn (r &Rec) call(n int) int {
	return r.f(r, n)
}

fn anonymous(f fn (&Rec, int) int) fn (int) int {
	rec := &Rec{
		f: f
	}
	return fn [rec] (n int) int {
		return rec.call(n)
	}
}

fn fib(n int) ?int {
	if n < 0 {
		return none
	}
	f := anonymous(fn (self &Rec, n int) int {
		if n < 2 {
			return n
		}
		return self.call(n - 1) + self.call(n - 2)
	})
	return f(n)
}

fn main() {
	for n in [-1, 0, 1, 2, 3, 4, 5, 10] {
		if r := fib(n) {
			println('Fib(${n}) = ${r}')
		} else {
			println('Fib(${n}) = None')
		}
	}
}
