// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_java.java (Rosetta Code has no Vala solution); uses GLib's Checksum. Task text: GFDL 1.3. See ATTRIBUTION.md.
// The digests are kept side by side in one flat byte array (Vala has no array of arrays in generics).
void sha256_into (uint8[] input, size_t length, uint8[] output, size_t out_offset) {
	var cs = new Checksum (ChecksumType.SHA256);
	cs.update (input, length);
	uint8[] digest = new uint8[32];
	size_t len = 32;
	cs.get_digest (digest, ref len);
	Memory.copy ((uint8*) output + out_offset, digest, 32);
}

void main (string[] args) {
	string filename = args.length > 1 ? args[1] : "rsc/title.png";
	uint8[] data;
	try {
		FileUtils.get_data (filename, out data);
	} catch (FileError e) {
		stderr.printf ("%s\n", e.message);
		Process.exit (1);
	}
	const int block_size = 1024;
	int length = (data.length + block_size - 1) / block_size;
	if (length == 0)
		return;
	uint8[] digests = new uint8[length * 32];
	for (int b = 0; b < length; b++) {
		int start = b * block_size;
		int n = int.min (block_size, data.length - start);
		sha256_into (data[start:start + n], n, digests, b * 32);
	}
	while (length > 1) {
		int j = 0;
		for (int i = 0; i < length; i += 2, ++j) {
			if (i + 1 < length) {
				uint8[] pair = new uint8[64];
				Memory.copy (pair, (uint8*) digests + i * 32, 64);
				sha256_into (pair, 64, digests, j * 32);
			} else {
				Memory.move ((uint8*) digests + j * 32, (uint8*) digests + i * 32, 32);
			}
		}
		length = j;
	}
	var sb = new StringBuilder ();
	for (int i = 0; i < 32; i++)
		sb.append_printf ("%02x", digests[i]);
	print ("%s\n", sb.str);
}
