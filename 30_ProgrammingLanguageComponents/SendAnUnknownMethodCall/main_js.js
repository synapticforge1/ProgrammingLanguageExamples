// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const example = new Object;
example.foo = function(x) {
    return 42 + x;
};

const name = "foo";
console.log(example[name](5));      // => 47
