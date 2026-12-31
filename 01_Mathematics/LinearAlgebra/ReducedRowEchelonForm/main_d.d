// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (double elements instead of int, one "[a, b, c, d]" line per row with %.1f like main_py.py). See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.array, std.conv, std.format;

void toReducedRowEchelonForm(T)(T[][] M) pure nothrow @nogc {
    if (M.empty)
        return;
    immutable nrows = M.length;
    immutable ncols = M[0].length;

    size_t lead;
    foreach (immutable r; 0 .. nrows) {
        if (ncols <= lead)
            return;
        {
            size_t i = r;
            while (M[i][lead] == 0) {
                i++;
                if (nrows == i) {
                    i = r;
                    lead++;
                    if (ncols == lead)
                        return;
                }
            }
            swap(M[i], M[r]);
        }

        M[r][] /= M[r][lead];
        foreach (j, ref mj; M)
            if (j != r)
                mj[] -= M[r][] * mj[lead];
        lead++;
    }
}

void main() {
    auto A = [[ 1.0, 2, -1,  -4],
              [ 2.0, 3, -1, -11],
              [-2.0, 0, -3,  22]];

    A.toReducedRowEchelonForm;
    foreach (row; A) {
        string[] parts;
        foreach (v; row)
            parts ~= format("%.1f", v);
        writeln("[", parts.join(", "), "]");
    }
}
