// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// It runs inside WSL, with stdin and stdout passed through.
string menu(string[] lst) {
    int n = lst.length;
    while (true) {
        print("\n   M E N U\n\n");
        for (int i = 0; i < n; i++) {
            print("%d: %s\n", i + 1, lst[i]);
        }
        print("\nEnter your choice 1 - %d : ", n);
        stdout.flush();
        string? line = stdin.read_line();
        if (line == null) {
            return "Exit";
        }
        int index;
        if (int.try_parse(line.strip(), out index) && index >= 1 && index <= n) {
            return lst[index - 1];
        }
    }
}

void main() {
    string[] lst = { "fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit" };
    while (true) {
        string choice = menu(lst);
        if (choice == "Exit") {
            print("\nGoodbye!\n");
            break;
        }
        print("\nYou chose : %s\n", choice);
    }
}
