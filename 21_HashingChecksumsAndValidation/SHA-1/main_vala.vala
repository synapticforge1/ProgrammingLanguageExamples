// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Written for this collection from the task description (Rosetta Code has no Vala solution; uses GLib.Checksum). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    print("%s\n", Checksum.compute_for_string(ChecksumType.SHA1, "Ars longa, vita brevis"));
}
