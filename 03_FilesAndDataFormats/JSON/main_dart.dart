// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import 'dart:convert';

main(){
	var data = jsonDecode('{ "foo": 1, "bar": [10, "apples"] }');
 
	var sample = { "blue": [1,2], "ocean": "water" };

	var json_string = jsonEncode(sample);

	print(json_string);
	print("foo = ${data["foo"]}");
	print("bar = ${jsonEncode(data["bar"])}");
}
