// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Written for this collection from the task description, using GLib.Checksum (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string input = "Hello, World!";
    string hash = Checksum.compute_for_string(ChecksumType.MD5, input);
    print("Original Text: %s\n", input);
    print("MD5 Hash:      %s\n", hash);
}
