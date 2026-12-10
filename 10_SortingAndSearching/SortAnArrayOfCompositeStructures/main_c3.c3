// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::sort;

struct Pair
{
    String name;
    String value;
}

fn void main()
{
    Pair[6] pairs = {
        { "David", "Manager" }, { "Alice", "Sales" }, { "Joanna", "Director" },
        { "Henry", "Admin" }, { "Tim", "Sales" }, { "Juan", "Admin" },
    };
    quicksort(pairs[..], fn int(Pair a, Pair b) => a.name.compare_to(b.name));
    foreach (p : pairs)
    {
        io::printfn("%-6s : %s", p.name, p.value);
    }
}
