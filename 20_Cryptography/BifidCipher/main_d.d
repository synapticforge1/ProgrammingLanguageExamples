// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_java.java (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.string : toUpper, replace;
import std.array : appender, join;
import std.conv : to;

struct Point { int row, col; }

class Bifid {
    private int n;
    private char[][] grid;
    private Point[char] coordinates;

    this(int n, string text) {
        assert(text.length == n * n, "Incorrect length of text");
        this.n = n;
        foreach (row; 0 .. n) {
            char[] cells;
            foreach (col; 0 .. n) {
                char ch = text[row * n + col];
                cells ~= ch;
                coordinates[ch] = Point(row, col);
            }
            grid ~= cells;
        }
        if (n == 5) {
            coordinates['J'] = coordinates['I'];
        }
    }

    // Letters that are not in the square (spaces) are ignored.
    string encrypt(string text) {
        int[] rowOne, rowTwo;
        foreach (ch; text) {
            if (auto c = ch in coordinates) {
                rowOne ~= c.row;
                rowTwo ~= c.col;
            }
        }
        rowOne ~= rowTwo;
        auto result = appender!string();
        for (size_t i = 0; i + 1 < rowOne.length; i += 2) {
            result.put(grid[rowOne[i]][rowOne[i + 1]]);
        }
        return result.data;
    }

    string decrypt(string text) {
        int[] row;
        foreach (ch; text) {
            if (auto c = ch in coordinates) {
                row ~= c.row;
                row ~= c.col;
            }
        }
        size_t middle = row.length / 2;
        auto result = appender!string();
        foreach (i; 0 .. middle) {
            result.put(grid[row[i]][row[middle + i]]);
        }
        return result.data;
    }

    // Prints the square the way Python's pprint prints a tuple of tuples.
    void display() {
        foreach (r; 0 .. n) {
            string[] cells;
            foreach (c; grid[r]) {
                cells ~= "'" ~ c.to!string ~ "'";
            }
            writeln((r == 0 ? "((" : " (") ~ cells.join(", ") ~ (r == n - 1 ? "))" : "),"));
        }
    }
}

void runTest(Bifid bifid, string message) {
    bifid.display();
    writeln("Message  : ", message);
    string encrypted = bifid.encrypt(message);
    writeln("Encrypted: ", encrypted);
    writeln("Decrypted: ", bifid.decrypt(encrypted));
    writeln();
}

void main() {
    string text = "The invasion will start on the first of January";
    auto typical = new Bifid(5, "ABCDEFGHIKLMNOPQRSTUVWXYZ");
    auto example = new Bifid(5, "BGWKZQPNDSIOAXEFCLUMTHYVR");
    auto playfire = new Bifid(5, "PLAYFIREXMBCDGHKNOQSTUVWZ");
    auto alnum = new Bifid(6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

    runTest(typical, "ATTACKATDAWN");
    runTest(example, "FLEEATONCE");
    runTest(typical, "FLEEATONCE");
    runTest(playfire, text.toUpper().replace("J", "I"));
    runTest(alnum, text.toUpper());
}
