// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V reflects at compile time: $for walks T.fields and T.methods. A struct embeds Base instead of inheriting from it;
// $for gives the fields in declaration order, then the methods named prop*.
// Changed (D102): the list is sorted by name, as in the other languages.
struct Base {
	base_prop      string
	protected_prop string = 'inherited protected value'
}

struct Example {
	Base
	prop1       string
	prop2       int
	private_prop string = 'private value'
}

fn (e Example) prop3() string {
	return 'property without backing field'
}

fn (e Example) prop4() string {
	return 'delegated value'
}

fn field_lines[T](obj T) []string {
	mut lines := []string{}
	$for field in T.fields {
		$if field.typ is string || field.typ is int {
			value := obj.$(field.name)
			lines << '${field.name:-13} -> ${value}'
		}
	}
	return lines
}

fn main() {
	example := Example{
		Base: Base{
			base_prop: 'inherited public value'
		}
		prop1: 'abc'
		prop2: 1
	}
	mut lines := field_lines(example.Base)
	lines << field_lines(example)
	$for method in Example.methods {
		$if method.return_type is string {
			value := example.$method()
			lines << '${method.name:-13} -> ${value}'
		}
	}
	lines.sort()
	println(lines.join('\n'))
}
