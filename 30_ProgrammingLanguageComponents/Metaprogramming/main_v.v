// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Based on the Rosetta Code V solution (GFDL 1.3), adapted so the output does not depend on the host. See ATTRIBUTION.md.
// Changed (D72): the RC program prints lines for 64-bit Linux and "Something Else"; here the compile-time $if
// branches choose between host-independent texts.
@[heap]
struct Foo {
}

fn (f Foo) test() int {
	return 123
}

fn (f Foo) test2() string {
	return "foo"
}

fn main() {
	foo := Foo{}
		
	$if ios || android {println("Running on a mobile device!")} $else {println("Not a mobile device.")}
	$if linux || windows || macos {println("A desktop operating system.")}
	os := $if windows || linux || macos {"a desktop OS"} $else {"Something Else"}
	println("Using ${os}")

	$for m in Foo.methods {
		$if m.return_type is int {
			print("${m.name} returns int: ")
			println(foo.$method())
		} $else $if m.return_type is string {
			print("${m.name} returns string: ")
			println(foo.$method())
		}
	}
}
