// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.traits;

T[][] matId(T)(in size_t n) pure nothrow if (isAssignable!(T, T)) {
    auto Id = new T[][](n, n);

    foreach (r, row; Id) {
        static if (__traits(compiles, {row[] = 0;})) {
            row[] = 0; // vector op doesn't work with T = BigInt
            row[r] = 1;
        } else {
            foreach (c; 0 .. n)
                row[c] = (c == r) ? 1 : 0;
        }
    }

    return Id;
}

void main() {
    import std.stdio;
    enum form = "%([%(%s, %)]%|\n%)";

    immutable id1 = matId!int(5);
    write("\nIdentity_Matrix_n5: \n\n");
    writefln(form, id1);
}
