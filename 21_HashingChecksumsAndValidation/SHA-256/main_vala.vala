// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Written for this collection from the task description (Rosetta Code has no Vala solution); uses GLib's Checksum. Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
	var text = "Rosetta code";
	print("%s\n", Checksum.compute_for_string(ChecksumType.SHA256, text));
}
