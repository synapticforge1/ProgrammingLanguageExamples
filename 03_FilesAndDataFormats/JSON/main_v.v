// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for the shared test data: json2.encode of a struct (V 0.5.3 removed the json module); json2 also loads the mixed array [10, "apples"], which a typed struct cannot hold. See ATTRIBUTION.md.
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
	println(json2.encode(sample))

	data := json2.decode[json2.Any]('{ "foo": 1, "bar": [10, "apples"] }') or {
		eprintln('Failed to decode json, error: ${err}')
		return
	}
	obj := data.as_map()
	println('foo = ${obj['foo']!.int()}')
	println('bar = ${obj['bar']!.json_str()}')
}
