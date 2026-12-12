// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.algorithm : map;
import std.array : join;
import std.conv : to;

void main() {
    auto cases = [
        [[1, 2], [3, 4]],
        [[3, 4], [1, 2]],
        [[1, 2], []],
        [[], [1, 2]],
        [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
        [[1, 2, 3], [30], [500, 100]],
        [[1, 2, 3], [], [500, 100]]
    ];
    foreach (c; cases) {
        writeln(c.map!(show).join(" x "));
        writeln("[", listProduct(c).map!(show).join(", "), "]");
        writeln();
    }
}

string show(int[] l) {
    return "[" ~ l.map!(to!string).join(", ") ~ "]";
}

// The RC range over two lists, generalised to any number of lists: an index per list.
auto listProduct(T)(T[][] lists) {
    struct Result {
        size_t[] idx;
        bool done;

        bool empty() {
            return done;
        }

        T[] front() {
            T[] r;
            foreach (k, i; idx)
                r ~= lists[k][i];
            return r;
        }

        void popFront() {
            for (int k = cast(int)idx.length - 1; k >= 0; k--) {
                if (++idx[k] < lists[k].length)
                    return;
                idx[k] = 0;
            }
            done = true;
        }
    }

    bool none = lists.length == 0;
    foreach (l; lists)
        if (l.length == 0)
            none = true;
    return Result(new size_t[lists.length], none);
}
