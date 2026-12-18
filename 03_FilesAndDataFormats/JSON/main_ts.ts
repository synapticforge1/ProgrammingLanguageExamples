// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints the serialized sample and the loaded foo and bar, the same lines every language prints (console.log of an object differs per language).
(function main() {
    const data = JSON.parse('{ "foo": 1, "bar": [10, "apples"] }');
    const sample: { [key: string]: number[] | string } = { "blue": [1, 2], "ocean": "water" };
    const jsonString: string = JSON.stringify(sample);
    
    console.log(jsonString);
    console.log(`foo = ${data.foo}`);
    console.log(`bar = ${JSON.stringify(data.bar)}`);
})()
