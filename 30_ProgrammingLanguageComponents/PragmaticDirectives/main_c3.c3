// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Padded
{
    char c;
    int i;
}

struct Packed @packed
{
    char c;
    int i;
}

fn int add(int a, int b) @noinline
{
    return a + b;
}

fn int sub(int a, int b) @inline
{
    return a - b;
}

fn int old_add(int a, int b) @deprecated("use add")
{
    return a + b;
}

fn void main()
{
    $assert Packed::size == 5 : "@packed removes the padding";
    io::printfn("Padded::size = %d", Padded::size);
    io::printfn("@packed Packed::size = %d", Packed::size);
    io::printfn("@noinline add(2, 3) = %d", add(2, 3));
    io::printfn("@inline sub(5, 3) = %d", sub(5, 3));
    io::printfn("@deprecated old_add(2, 3) = %d", old_add(2, 3));
    $if void*::size == 8:
        io::printn("$if void*::size == 8: 64-bit pointers, this branch compiled");
    $else
        io::printn("$if void*::size == 8: off, branch not compiled");
    $endif
    io::printn("$assert Packed::size == 5 passed at compile time");
}
