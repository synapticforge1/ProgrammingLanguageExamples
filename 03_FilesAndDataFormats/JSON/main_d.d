// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.json;

void main() {
    // toJSON writes object keys in sorted order, so the output is the same on every run
    JSONValue sample = JSONValue(["blue": JSONValue([1, 2]), "ocean": JSONValue("water")]);
    writeln(toJSON(sample));

    auto j = parseJSON(`{ "foo": 1, "bar": [10, "apples"] }`);
    writeln("foo = ", j["foo"].integer);
    writeln("bar = ", toJSON(j["bar"]));
}
