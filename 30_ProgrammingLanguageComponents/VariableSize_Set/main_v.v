// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared variable list. See ATTRIBUTION.md.
// V has no complex type: a struct of two floats stands in for it (the c and c_min lines are added).
struct Complex {
	re f64
	im f64
}

struct ComplexF {
	re f32
	im f32
}

fn main() {
    b := true
    // Note (V 0.5.3 and later): int is 64 bits wide (it was 32), and a string, which holds two ints, takes 24 bytes (it was 16).
    i := 5   // default type is int
    r := '5'
    f := 5.0  // default type is float64
    c := Complex{0, 5.0}
    println("b: ${sizeof(b)} bytes")
    println("i: ${sizeof(i)} bytes")
    println("r: ${sizeof(r)} bytes")
    println("f: ${sizeof(f)} bytes")
    println("c: ${sizeof(c)} bytes")
    i_min := i8(5)
    r_min := `5`
    f_min := f32(5.0)
    c_min := ComplexF{0, 5.0}
    println("i_min: ${sizeof(i_min)} bytes")
    println("r_min: ${sizeof(r_min)} bytes")
    println("f_min: ${sizeof(f_min)} bytes")
    println("c_min: ${sizeof(c_min)} bytes")
}
