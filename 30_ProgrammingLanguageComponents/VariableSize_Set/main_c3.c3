// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's @sizeof() takes a value, so each size is taken from a variable. C3 has no complex type in its core: a struct of two floating point numbers stands in for it.
import std::io;

struct Complex { double re; double im; }
struct ComplexF { float re; float im; }

fn void main()
{
    int i = 5;
    char r = '5';
    double f = 5.0;
    Complex c = { 0, 5.0 };
    io::printfn("i: %d bytes", @sizeof(i));
    io::printfn("r: %d bytes", @sizeof(r));
    io::printfn("f: %d bytes", @sizeof(f));
    io::printfn("c: %d bytes", @sizeof(c));
    ichar iMin = 5;
    char rMin = '5';
    float fMin = 5.0f;
    ComplexF cMin = { 0, 5.0f };
    io::printfn("iMin: %d bytes", @sizeof(iMin));
    io::printfn("rMin: %d bytes", @sizeof(rMin));
    io::printfn("fMin: %d bytes", @sizeof(fMin));
    io::printfn("cMin: %d bytes", @sizeof(cMin));
}
