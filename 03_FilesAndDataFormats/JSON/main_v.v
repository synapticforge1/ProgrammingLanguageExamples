// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for the shared test data: json.encode of a struct as there; x.json2 loads the mixed array [10, "apples"], which a typed struct cannot hold. See ATTRIBUTION.md.
import json
import x.json2

struct Sample {
	blue  []int
	ocean string
}

fn main() {
	sample := Sample{
		blue:  [1, 2]
		ocean: 'water'
	}
	println(json.encode(sample))

	data := json2.decode[json2.Any]('{ "foo": 1, "bar": [10, "apples"] }') or {
		eprintln('Failed to decode json, error: ${err}')
		return
	}
	obj := data.as_map()
	println('foo = ${obj['foo']!.int()}')
	println('bar = ${obj['bar']!.json_str()}')
}
