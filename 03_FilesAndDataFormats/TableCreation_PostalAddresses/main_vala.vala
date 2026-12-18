// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_vala/ (D82); removal retries (Windows can briefly hold a deleted file).
const int RECORD_LENGTH = 127; // 8 bytes id, 2 bytes text length, 117 bytes text
const string FILE_NAME = "work_vala/addresses.dat";

struct Address {
    public uint64 id;
    public string name;
    public string street;
    public string city;
    public string state;
    public string zip_code;
}

// Windows can briefly hold a deleted file, so removal retries.
void remove_work () {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove (FILE_NAME);
        DirUtils.remove ("work_vala");
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) return;
        Thread.usleep (20000);
    }
    error ("cannot remove work_vala");
}

string to_fixed_length (string s, int n) {
    var sb = new StringBuilder (s);
    while (sb.len < n) sb.append_c (' ');
    return sb.str.substring (0, n);
}

string trim_end (string s) {
    int n = s.length;
    while (n > 0 && s[n - 1] == ' ') n--;
    return s.substring (0, n);
}

void write_record (Address a) {
    string text = to_fixed_length (a.name, 30) + to_fixed_length (a.street, 50) + to_fixed_length (a.city, 25)
                  + a.state + to_fixed_length (a.zip_code, 10);
    uint8[] rec = new uint8[10 + text.length];
    for (int i = 0; i < 8; i++) rec[i] = (uint8) (a.id >> (56 - 8 * i));
    rec[8] = (uint8) (text.length >> 8);
    rec[9] = (uint8) (text.length & 0xff);
    for (int i = 0; i < text.length; i++) rec[10 + i] = (uint8) text[i];
    var f = FileStream.open (FILE_NAME, "r+b");
    f.seek ((long) ((a.id - 1) * RECORD_LENGTH), FileSeek.SET);
    f.write (rec);
}

Address read_record (uint64 id) {
    uint8[] rec = new uint8[RECORD_LENGTH];
    var f = FileStream.open (FILE_NAME, "rb");
    f.seek ((long) ((id - 1) * RECORD_LENGTH), FileSeek.SET);
    f.read (rec);
    uint64 id2 = 0;
    for (int i = 0; i < 8; i++) id2 = (id2 << 8) | rec[i];
    if (id != id2) {
        print ("Database is corrupt\n");
        Process.exit (1);
    }
    int n = (rec[8] << 8) | rec[9];
    var sb = new StringBuilder ();
    for (int i = 0; i < n; i++) sb.append_c ((char) rec[10 + i]);
    string text = sb.str;
    return { id, trim_end (text.substring (0, 30)), trim_end (text.substring (30, 50)),
             trim_end (text.substring (80, 25)), text.substring (105, 2), trim_end (text.substring (107)) };
}

void main () {
    remove_work ();
    if (DirUtils.create_with_parents ("work_vala", 0755) != 0) {
        error ("Unable to create work_vala");
    }
    try {
        FileUtils.set_contents (FILE_NAME, "");
    } catch (FileError e) {
        error ("%s", e.message);
    }
    Address[] addresses = {
        { 1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301" },
        { 2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500" }
    };
    // write the address records to the file
    foreach (var a in addresses) write_record (a);

    // now read them back in reverse order and print them out
    for (int i = 2; i >= 1; i--) {
        var a = read_record (i);
        print ("Id       : %llu\nName     : %s\nStreet   : %s\nCity     : %s\nState    : %s\nZip Code : %s\n\n",
               a.id, a.name, a.street, a.city, a.state, a.zip_code);
    }
    remove_work ();
}
