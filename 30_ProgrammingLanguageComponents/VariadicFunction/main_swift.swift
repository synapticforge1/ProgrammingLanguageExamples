// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func printAll<T>(things: T...) {
  // "things" is a [T]
  for i in things {
    print(i)
  }
}

printAll(things: "Mary", "had", "a", "little", "lamb")
// Swift cannot spread an array into a variadic call, so the runtime list is printed through the same loop
let args = ["Rosetta", "Code", "Is", "Awesome!"]
for i in args {
  print(i)
}
