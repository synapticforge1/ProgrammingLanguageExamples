// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    string file_contents;
    try {
        FileUtils.get_contents("rsc/input.txt", out file_contents);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    print("%s\n", file_contents);
}
