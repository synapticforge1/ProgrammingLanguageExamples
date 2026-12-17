// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V reflects at compile time: $for walks T.fields and T.methods. A struct embeds Base instead of inheriting from it;
// the fields are listed in declaration order, then the methods named prop*.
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

fn show_fields[T](obj T) {
	$for field in T.fields {
		$if field.typ is string || field.typ is int {
			value := obj.$(field.name)
			println('${field.name:-13} -> ${value}')
		}
	}
}

fn main() {
	example := Example{
		Base: Base{
			base_prop: 'inherited public value'
		}
		prop1: 'abc'
		prop2: 1
	}
	show_fields(example.Base)
	show_fields(example)
	$for method in Example.methods {
		$if method.return_type is string {
			value := example.$method()
			println('${method.name:-13} -> ${value}')
		}
	}
}
