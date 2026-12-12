// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format (words are runs of letters, digits and '_'; ties keep first-seen order). See ATTRIBUTION.md.
import std.algorithm : sort;
import std.array : appender;
import std.conv : to;
import std.file : readText;
import std.range : take;
import std.stdio : writefln, writeln;
import std.typecons : Tuple;
import std.uni : isAlphaNum, toLower;

//Container for a word, how many times it has been seen and where it was first seen
alias Pair = Tuple!(string, "k", int, "v", int, "first");

void main() {
    int[string] wcnt;
    int[string] firstSeen;

    //Read the whole file and split it into words
    auto text = readText("rsc/les_mis_135-0.txt");
    dstring cur;
    void flush() {
        if (cur.length == 0) return;
        string w = to!string(cur);
        //Increment the times the word has been seen
        if (w !in wcnt) firstSeen[w] = cast(int) firstSeen.length;
        wcnt[w]++;
        cur.length = 0;
    }
    foreach (dchar ch; text) {
        if (isAlphaNum(ch) || ch == '_') cur ~= toLower(ch);
        else flush();
    }
    flush();

    //Associative arrays cannot be sort, so put the key/value in an array
    auto wb = appender!(Pair[]);
    foreach(k,v; wcnt) {
        wb.put(Pair(k,v,firstSeen[k]));
    }
    Pair[] sw = wb.data.dup;

    //Sort the array (most frequent first, ties by first occurrence), and display the top ten values
    writefln("%10s %6s", "WORD", "COUNT");
    foreach (word; sw.sort!"a.v>b.v || (a.v==b.v && a.first<b.first)".take(10)) {
        writefln("%10s %6s", word.k, word.v);
    }
}
