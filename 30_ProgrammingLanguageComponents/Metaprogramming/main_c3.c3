// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no preprocessor; its macros are typed and hygienic, and $-statements run at compile time.
module main;
import std::io;

macro min(x, y) => x < y ? x : y;

// a macro that takes a body: the C ITERATE_LIST idea
macro @repeat(int n; @body(int i))
{
    for (int i = 0; i < n; i++) @body(i);
}

macro describe($Type)
{
    $if $Type::kind == TypeKind.FLOAT:
        return "floating point";
    $else
        return "not floating point";
    $endif
}

fn void main()
{
    $assert int::size == 4 : "int is 4 bytes";
    io::printfn("%d %.1f", min(1, 2), min(3.5, 2.5));
    @repeat(3; int i)
    {
        io::printfn("repeat body, i = %d", i);
    };
    io::printfn("double: %s, int: %s", describe(double), describe(int));
    $for var $i = 0; $i < 3; $i++:
        io::printfn("unrolled at compile time: %d", $i);
    $endfor
}
