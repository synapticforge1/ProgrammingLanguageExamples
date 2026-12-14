// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Bifid : Object {
    private int n;
    private string square;

    public Bifid (int n, string text) {
        assert (text.length == n * n);
        this.n = n;
        this.square = text;
    }

    // Position of a letter in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
    private int find (char ch) {
        char c = (n == 5 && ch == 'J') ? 'I' : ch;
        for (int i = 0; i < square.length; i++) {
            if (square[i] == c) {
                return i;
            }
        }
        return -1;
    }

    // Letters that are not in the square (spaces) are ignored.
    public string encrypt (string text) {
        var rowOne = new Array<int> ();
        var rowTwo = new Array<int> ();
        for (int i = 0; i < text.length; i++) {
            int p = find (text[i]);
            if (p >= 0) {
                int pr = p / n;
                rowOne.append_val (pr);
                int pc = p % n;
                rowTwo.append_val (pc);
            }
        }
        for (int i = 0; i < rowTwo.length; i++) {
            int v = rowTwo.index (i);
            rowOne.append_val (v);
        }
        var result = new StringBuilder ();
        for (int i = 0; i + 1 < rowOne.length; i += 2) {
            result.append_c (square[rowOne.index (i) * n + rowOne.index (i + 1)]);
        }
        return result.str;
    }

    public string decrypt (string text) {
        var row = new Array<int> ();
        for (int i = 0; i < text.length; i++) {
            int p = find (text[i]);
            if (p >= 0) {
                int pr = p / n;
                row.append_val (pr);
                int pc = p % n;
                row.append_val (pc);
            }
        }
        int middle = (int) row.length / 2;
        var result = new StringBuilder ();
        for (int i = 0; i < middle; i++) {
            result.append_c (square[row.index (i) * n + row.index (middle + i)]);
        }
        return result.str;
    }

    // Prints the square the way Python's pprint prints a tuple of tuples.
    public void display () {
        for (int r = 0; r < n; r++) {
            var line = new StringBuilder (r == 0 ? "((" : " (");
            for (int c = 0; c < n; c++) {
                if (c > 0) {
                    line.append (", ");
                }
                line.append ("'%c'".printf (square[r * n + c]));
            }
            line.append (r == n - 1 ? "))" : "),");
            print ("%s\n", line.str);
        }
    }
}

void run_test (Bifid bifid, string message) {
    bifid.display ();
    print ("Message  : %s\n", message);
    string encrypted = bifid.encrypt (message);
    print ("Encrypted: %s\n", encrypted);
    print ("Decrypted: %s\n\n", bifid.decrypt (encrypted));
}

void main () {
    string text = "The invasion will start on the first of January";
    var typical = new Bifid (5, "ABCDEFGHIKLMNOPQRSTUVWXYZ");
    var example = new Bifid (5, "BGWKZQPNDSIOAXEFCLUMTHYVR");
    var playfire = new Bifid (5, "PLAYFIREXMBCDGHKNOQSTUVWZ");
    var alnum = new Bifid (6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

    run_test (typical, "ATTACKATDAWN");
    run_test (example, "FLEEATONCE");
    run_test (typical, "FLEEATONCE");
    run_test (playfire, text.up ().replace ("J", "I"));
    run_test (alnum, text.up ());
}
