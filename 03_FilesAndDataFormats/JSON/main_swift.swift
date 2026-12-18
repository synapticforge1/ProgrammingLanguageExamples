// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (sortedKeys makes the key order fixed). See ATTRIBUTION.md.
import Foundation

let jsonString = "{ \"foo\": 1, \"bar\": [10, \"apples\"] }"

let obj = [
	"blue": [1, 2],
	"ocean": "water"
] as [String : Any]

if let objData = try? JSONSerialization.data(withJSONObject: obj, options: .sortedKeys) {
	if let jsonString2 = String(data: objData, encoding: .utf8) {
		print(jsonString2)
	}
}

if let jsonData = jsonString.data(using: .utf8) {
	if let jsonObject = try? JSONSerialization.jsonObject(with: jsonData, options: .allowFragments) as? [String: Any] {
		print("foo = \(jsonObject["foo"]!)")
		if let barData = try? JSONSerialization.data(withJSONObject: jsonObject["bar"]!, options: []) {
			print("bar = \(String(data: barData, encoding: .utf8)!)")
		}
	}
}
