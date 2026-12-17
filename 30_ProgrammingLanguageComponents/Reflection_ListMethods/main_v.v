// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V has no inheritance; MyClass embeds MySuperClass. `$for method in T.methods` lists the methods of one type at compile
// time, so the program walks MyClass and then MySuperClass; it shows each method's parameter count, sorted by name.
// V reports no access level for a method (pub or not), so none is shown.
struct MySuperClass {}

fn (s MySuperClass) my_super_class_method() {}

struct MyClass {
	MySuperClass
}

fn (c MyClass) my_public_method() {}

pub fn (c MyClass) my_internal_method() {}

fn (c MyClass) my_protected_method() {}

fn (c MyClass) my_private_method() {}

fn list_methods[T]() []string {
	mut lines := []string{}
	$for method in T.methods {
		lines << '${method.name}, ${method.args.len} parameters'
	}
	return lines
}

fn main() {
	mut lines := list_methods[MyClass]()
	lines << list_methods[MySuperClass]()
	lines.sort()
	println('List of methods declared in MyClass and its superclasses:\n')
	for line in lines {
		println(line)
	}
}
