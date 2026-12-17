// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no complex type: a struct of two floating point numbers stands in for it.
struct Cplx { public double re; public double im; }
struct CplxF { public float re; public float im; }

void main() {
    print("i: %zu bytes\n", sizeof(int));
    print("r: %zu bytes\n", sizeof(unichar));
    print("f: %zu bytes\n", sizeof(double));
    print("c: %zu bytes\n", sizeof(Cplx));
    print("iMin: %zu bytes\n", sizeof(int8));
    print("rMin: %zu bytes\n", sizeof(uint8));
    print("fMin: %zu bytes\n", sizeof(float));
    print("cMin: %zu bytes\n", sizeof(CplxF));
}
