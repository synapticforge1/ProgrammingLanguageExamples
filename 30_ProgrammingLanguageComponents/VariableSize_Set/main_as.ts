// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript's sizeof<T>() gives a type's size; it has no complex type, so a class of two floats stands in for it.
class Complex { re: f64 = 0; im: f64 = 5; }
class ComplexF { re: f32 = 0; im: f32 = 5; }

function show(name: string, size: usize): void {
  console.log(name + ": " + size.toString() + " bytes");
}

show("i", sizeof<i32>()); // default integer type is i32
show("r", sizeof<u16>()); // a string character is a UTF-16 code unit
show("f", sizeof<f64>());
show("c", offsetof<Complex>("im") + sizeof<f64>());
show("iMin", sizeof<i8>());
show("rMin", sizeof<u8>());
show("fMin", sizeof<f32>());
show("cMin", offsetof<ComplexF>("im") + sizeof<f32>());
