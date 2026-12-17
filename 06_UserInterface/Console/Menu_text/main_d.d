// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
import std.stdio, std.conv, std.string, std.array, std.typecons;

string menuSelect(in string[] entries) {
    static Nullable!(int, -1) validChoice(in string input,
                                          in int nEntries)
    pure nothrow {
        try {
            immutable n = input.to!int;

            return typeof(return)((n >= 1 && n <= nEntries) ? n : -1);
        } catch (Exception e) // Very generic
            return typeof(return)(-1); // Not valid.
    }

    if (entries.empty)
        return "";

    while (true) {
        "\n   M E N U\n".writeln;
        foreach (immutable i, const entry; entries)
            writefln("%d: %s", i + 1, entry);
        writef("\nEnter your choice 1 - %d : ", entries.length);
        stdout.flush;

        auto line = readln;
        if (line is null)
            return "Exit";
        immutable input = line.chomp;

        immutable choice = validChoice(input, cast(int) entries.length);

        if (!choice.isNull)
            return entries[choice - 1]; // We have a valid choice.
    }
}

void main() {
    immutable items = ["fee fie", "huff and puff",
                       "mirror mirror", "tick tock", "Exit"];

    while (true) {
        immutable choice = items.menuSelect;
        if (choice == "Exit") {
            writeln("\nGoodbye!");
            break;
        }
        writeln("\nYou chose : ", choice);
    }
}
