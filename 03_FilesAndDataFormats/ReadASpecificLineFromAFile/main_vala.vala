// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/input.txt", out text);
    } catch (FileError e) {
        print("File 'input.txt' not found.\n");
        return;
    }
    // lines as Python's readlines() counts them: empty lines count, a final newline adds none
    string[] lines = text.split("\n");
    int count = lines.length;
    if (count > 0 && lines[count - 1] == "") count--;
    if (count < 7) {
        print("There are only %d lines in the file\n", count);
    } else {
        string line7 = lines[6].strip();
        if (line7 == "") {
            print("The seventh line is empty\n");
        } else {
            print("The seventh line is : %s\n", line7);
        }
    }
}
