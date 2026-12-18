// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.file : readText, FileException;
import std.stdio : writeln;

void main() {
    try {
        // foreach over a string with a dchar variable decodes one UTF-8 character at a time.
        foreach (dchar c; readText("rsc/input.txt"))
            writeln(c);
    } catch (FileException e) {
        writeln("An error occurred: can not read rsc/input.txt");
    }
}
