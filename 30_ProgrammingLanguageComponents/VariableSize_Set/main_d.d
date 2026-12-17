// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared variable list. See ATTRIBUTION.md.
// The RC snippets (byte, ubyte, char, bool, an empty struct) are kept; D's complex types are gone, so std.complex is used.
import std.stdio;
import std.complex;

struct Empty { }

void main()
{
    byte b;
    ubyte ub;
    char ch;
    bool t;
    writefln("byte: %d bytes", b.sizeof);
    writefln("ubyte: %d bytes", ub.sizeof);
    writefln("char: %d bytes", ch.sizeof);
    writefln("bool: %d bytes", t.sizeof);
    writefln("Empty: %d bytes", Empty.sizeof); // RC: print 1

    int i = 5;
    dchar r = '5';
    double f = 5.0;
    auto c = complex(0.0, 5.0);
    writefln("i: %d bytes", i.sizeof);
    writefln("r: %d bytes", r.sizeof);
    writefln("f: %d bytes", f.sizeof);
    writefln("c: %d bytes", c.sizeof);
    byte iMin = 5;
    char rMin = '5';
    float fMin = 5.0f;
    auto cMin = complex(0.0f, 5.0f);
    writefln("iMin: %d bytes", iMin.sizeof);
    writefln("rMin: %d bytes", rMin.sizeof);
    writefln("fMin: %d bytes", fMin.sizeof);
    writefln("cMin: %d bytes", cMin.sizeof);
}
