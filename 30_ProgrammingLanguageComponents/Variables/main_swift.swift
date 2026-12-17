// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func show(_ example1: Any, _ example2: Double, _ example3: Bool, _ example4: String) {
    print("\(example1) \(example2) \(example3 ? "True" : "False") \(example4)")
}

var example1: Any = 3            // Swift also has the special type Any, which can hold any type
var example2 = 3.0               // Swift can infer the type of variables
let example3: Bool = true        // RC: let letStr:String = "This is a constant"
var example4 = "hello"           // RC: var str = "Hello, playground" // String
show(example1, example2, example3, example4)

example1 = "goodbye"
show(example1, example2, example3, example4)
