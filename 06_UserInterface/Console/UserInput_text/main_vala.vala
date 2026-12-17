// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// It runs inside WSL, with stdin and stdout passed through.
void main() {
    print("Enter a Number: ");
    stdout.flush();
    string? line = stdin.read_line();
    int number = 0;
    if (line == null || !int.try_parse(line.strip(), out number)) {
        print("Error: Please enter a valid integer for the number.\n");
        return;
    }
    print("Enter a String: ");
    stdout.flush();
    string? str = stdin.read_line();
    if (str == null) {
        str = "";
    }
    print("\n--- Results ---\nYour input:\n %d %s\n", number, str.replace("\r", ""));
}
