// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Adapted from the Rosetta Code V (Vlang) solution (GFDL 1.3), updated for V 0.5.2 (a named function type IntFn) and the shared output format. See ATTRIBUTION.md.
// Y combinator, in V.
// The stateless fixed-point combinator Y, so recursive functions
// can be built from plain lambdas that receive their recursive
// self as an argument. V function values cannot name their own
// type directly, so self-application goes through a small wrapper
// struct whose function field takes the wrapper itself:
//   Y g = (fun w -> g (fun n -> w.w n)) (fun w -> g (fun n -> w.w n))
// factorial and fibonacci are then written as stateless lambdas
// over an explicit `rec` argument - neither names itself.

type IntFn = fn (int) int

struct SelfApp {
	f fn (SelfApp) IntFn
}

fn y(g fn (IntFn) IntFn) IntFn {
	apply := fn [g] (w SelfApp) IntFn {
		return g(fn [w] (n int) int {
			return w.f(w)(n)
		})
	}
	w := SelfApp{
		f: apply
	}
	return w.f(w)
}

fn main() {
	factorial := y(fn (rec IntFn) IntFn {
		return fn [rec] (n int) int {
			return if n <= 1 { 1 } else { n * rec(n - 1) }
		}
	})
	mut facts := []string{}
	for n in 1 .. 11 {
		facts << factorial(n).str()
	}
	println('Factorial(1..10)   : ${facts.join('  ')}')
	fibonacci := y(fn (rec IntFn) IntFn {
		return fn [rec] (n int) int {
			return if n <= 2 { 1 } else { rec(n - 1) + rec(n - 2) }
		}
	})
	mut fibs := []string{}
	for n in 1 .. 11 {
		fibs << fibonacci(n).str()
	}
	println('Fibonacci(1..10)   : ${fibs.join('  ')}')
}
