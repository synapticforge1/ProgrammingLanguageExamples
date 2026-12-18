// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_d/ (D82); removal retries (Windows can briefly hold a deleted file).
import std.file;
import std.stdio;
import std.string : leftJustify, stripRight;
import core.thread : Thread;
import core.time : msecs;

enum recordLength = 127; // 8 bytes id, 2 bytes text length, 117 bytes text
enum fileName = "work_d/addresses.dat";

struct Address {
    ulong id;
    string name, street, city, state, zipCode;
}

// Windows can briefly hold a deleted file, so removal retries.
void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (Exception e) {}
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
    throw new Exception("cannot remove work_d");
}

string toFixedLength(string s, size_t n) {
    return leftJustify(s, n)[0 .. n];
}

void writeRecord(Address a) {
    string text = toFixedLength(a.name, 30) ~ toFixedLength(a.street, 50) ~ toFixedLength(a.city, 25)
                  ~ a.state ~ toFixedLength(a.zipCode, 10);
    ubyte[] rec = new ubyte[10];
    foreach (i; 0 .. 8) rec[i] = cast(ubyte)(a.id >> (56 - 8 * i));
    rec[8] = cast(ubyte)(text.length >> 8);
    rec[9] = cast(ubyte)(text.length & 0xff);
    rec ~= cast(const(ubyte)[]) text;
    auto f = File(fileName, "r+b");
    f.seek((a.id - 1) * recordLength);
    f.rawWrite(rec);
    f.close();
}

Address readRecord(ulong id) {
    ubyte[] rec = new ubyte[recordLength];
    auto f = File(fileName, "rb");
    f.seek((id - 1) * recordLength);
    f.rawRead(rec);
    f.close();
    ulong id2 = 0;
    foreach (i; 0 .. 8) id2 = (id2 << 8) | rec[i];
    if (id != id2) {
        writeln("Database is corrupt");
        import core.stdc.stdlib : exit;
        exit(1);
    }
    size_t n = (rec[8] << 8) | rec[9];
    string text = cast(string) rec[10 .. 10 + n].idup;
    return Address(id, text[0 .. 30].stripRight(), text[30 .. 80].stripRight(), text[80 .. 105].stripRight(),
                   text[105 .. 107], text[107 .. $].stripRight());
}

void main() {
    removeWork();
    mkdirRecurse("work_d");
    std.file.write(fileName, cast(void[]) null);
    Address[] addresses = [
        Address(1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
        Address(2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500"),
    ];
    // write the address records to the file
    foreach (a; addresses) writeRecord(a);

    // now read them back in reverse order and print them out
    foreach_reverse (i; 1 .. 3) {
        auto a = readRecord(i);
        writefln("Id       : %d\nName     : %s\nStreet   : %s\nCity     : %s\nState    : %s\nZip Code : %s\n",
                 a.id, a.name, a.street, a.city, a.state, a.zipCode);
    }
    removeWork();
}
