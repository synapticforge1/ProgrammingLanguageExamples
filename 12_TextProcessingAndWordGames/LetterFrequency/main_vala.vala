// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data (GLib only, no Gee). See ATTRIBUTION.md.
void main() {
    var file = FileStream.open("rsc/unixdict.txt", "r");
    if (file == null) {
        stderr.printf("cannot open rsc/unixdict.txt\n");
        return;
    }

    int[] counter = new int[256];

    string? line = file.read_line();
    while (line != null) {
        for (int x = 0; x < line.length; x++) {
            counter[(uint8) line[x]] = counter[(uint8) line[x]] + 1;
        }
        line = file.read_line();
    }

    for (int c = 'a'; c <= 'z'; c++) {
        stdout.printf("%c=%d\n", c, counter[c] + counter[c - 32]);
    }
}
