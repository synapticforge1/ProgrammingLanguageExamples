// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data (V has no method-missing hook, so it keeps its map of names to functions). See ATTRIBUTION.md.
struct Example {
mut:
	methods map[string]fn (args []string) // map names to functions
}

fn (mut ex Example) call_method(name string, args []string) {
	if name in ex.methods {
		ex.methods[name](args) // call existing method
	} else {
		println('tried to handle unknown method ${name}')
		if args.len != 0 {
			println("it had arguments: ('${args.join("', '")}'${if args.len == 1 { ',' } else { '' }})")
		}
	}
}

fn main() {
	mut ex := Example{}
	ex.methods['foo'] = fn (args []string) {
		println('this is foo')
	}
	ex.methods['bar'] = fn (args []string) {
		println('this is bar')
	}
	ex.call_method('foo', [])
	ex.call_method('bar', [])
	ex.call_method('grill', [])
	ex.call_method('ding', ['dong'])
}
